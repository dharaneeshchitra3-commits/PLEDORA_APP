#include "http_server.hpp"
#include "db.hpp"
#include "json.hpp"
#include <ctime>
#include <sstream>

namespace pledora {

static Database& db() {
  static Database instance("pledora.db");
  return instance;
}

static std::string timestamp() {
  std::time_t t = std::time(nullptr);
  char buf[32];
  std::strftime(buf, sizeof(buf), "%Y-%m-%dT%H:%M:%SZ", std::gmtime(&t));
  return buf;
}

static Json rowToJson(const std::map<std::string, std::string>& row, const std::vector<std::string>& intCols = {}) {
  Json j = Json::object();
  for (const auto& kv : row) {
    bool isInt = false;
    for (const auto& c : intCols) if (c == kv.first) isInt = true;
    if (isInt) j.obj[kv.first] = Json::integer(atoll(kv.second.c_str()));
    else j.obj[kv.first] = Json::text(kv.second);
  }
  return j;
}

static HttpResponse jsonResponse(int status, const Json& body) {
  HttpResponse r;
  r.status = status;
  r.body = body.dump();
  return r;
}

static HttpResponse errorResponse(int status, const std::string& message) {
  Json j = Json::object();
  j.obj["error"] = Json::text(message);
  return jsonResponse(status, j);
}

static std::string pathOnly(const std::string& path) {
  auto q = path.find('?');
  return q == std::string::npos ? path : path.substr(0, q);
}

static std::string lastSegment(const std::string& path) {
  auto p = pathOnly(path);
  auto slash = p.find_last_of('/');
  return slash == std::string::npos ? p : p.substr(slash + 1);
}

HttpResponse handleRequest(const HttpRequest& req) {
  if (req.method == "OPTIONS") {
    HttpResponse r;
    r.status = 204;
    r.body = "";
    return r;
  }
  const std::string path = pathOnly(req.path);
  const std::string method = req.method;

  if (method == "GET" && path == "/api/health") {
    Json j = Json::object();
    j.obj["status"] = Json::text("ok");
    j.obj["service"] = Json::text("PLEDORA C++ REST API");
    return jsonResponse(200, j);
  }

  if (path == "/api/pledges") {
    if (method == "GET") {
      Json arr = Json::array();
      for (const auto& row : db().query("SELECT * FROM pledges ORDER BY id DESC"))
        arr.arr.push_back(rowToJson(row, {"id"}));
      return jsonResponse(200, arr);
    }
    if (method == "POST") {
      Json body;
      if (!JsonParser(req.body).parse(body) || body.type != Json::Object)
        return errorResponse(400, "Invalid JSON object");
      std::string category = Database::escape(body.strOr("category"));
      std::string title = Database::escape(body.strOr("title"));
      std::string commitment = Database::escape(body.strOr("commitment"));
      std::string status = Database::escape(body.strOr("status", "accepted"));
      std::string now = timestamp();
      std::string sql = "INSERT INTO pledges (category,title,commitment,status,created_at,updated_at) VALUES ('" +
          category + "','" + title + "','" + commitment + "','" + status + "','" + now + "','" + now + "')";
      if (!db().exec(sql)) return errorResponse(500, "Could not create pledge");
      Json j = Json::object();
      j.obj["id"] = Json::integer(db().lastInsertRowid());
      j.obj["status"] = Json::text(status);
      j.obj["message"] = Json::text("Pledge created");
      return jsonResponse(201, j);
    }
  }

  if (path.rfind("/api/pledges/", 0) == 0) {
    std::string id = Database::escape(lastSegment(path));
    if (method == "PUT") {
      Json body;
      if (!JsonParser(req.body).parse(body) || body.type != Json::Object)
        return errorResponse(400, "Invalid JSON object");
      std::string setClause;
      if (auto v = body.get("status")) setClause += "status='" + Database::escape(v->str) + "',";
      if (auto v = body.get("title")) setClause += "title='" + Database::escape(v->str) + "',";
      if (auto v = body.get("commitment")) setClause += "commitment='" + Database::escape(v->str) + "',";
      if (setClause.empty()) return errorResponse(400, "No fields to update");
      setClause += "updated_at='" + timestamp() + "'";
      db().exec("UPDATE pledges SET " + setClause + " WHERE id=" + id);
      Json j = Json::object();
      j.obj["message"] = Json::text("Pledge updated");
      return jsonResponse(200, j);
    }
    if (method == "DELETE") {
      db().exec("DELETE FROM pledges WHERE id=" + id);
      Json j = Json::object();
      j.obj["message"] = Json::text("Pledge deleted");
      return jsonResponse(200, j);
    }
  }

  if (path == "/api/activities" && method == "GET") {
    Json arr = Json::array();
    for (const auto& row : db().query("SELECT * FROM challenges ORDER BY id"))
      arr.arr.push_back(rowToJson(row, {"id", "done"}));
    return jsonResponse(200, arr);
  }

  if (path.rfind("/api/activities/", 0) == 0 && method == "POST") {
    std::string id = Database::escape(lastSegment(path));
    Json body;
    JsonParser(req.body).parse(body);
    bool done = body.get("done") ? body.get("done")->b : true;
    db().exec("UPDATE challenges SET done=" + std::string(done ? "1" : "0") + " WHERE id=" + id);
    Json j = Json::object();
    j.obj["id"] = Json::integer(atoll(id.c_str()));
    j.obj["done"] = Json::boolean(done);
    return jsonResponse(200, j);
  }

  if (path == "/api/resources" && method == "GET") {
    Json arr = Json::array();
    for (const auto& row : db().query("SELECT * FROM resources ORDER BY id"))
      arr.arr.push_back(rowToJson(row, {"id"}));
    return jsonResponse(200, arr);
  }

  if (path == "/api/quizzes" && method == "GET") {
    Json arr = Json::array();
    const char* questions[] = {
      "What is the main goal of cultural preservation?",
      "Which of these is an intangible cultural heritage?",
      "Why are mother tongues important?",
      "How can an individual support traditional artisans?",
      "What makes a heritage monument 'living'?"
    };
    for (int i = 0; i < 5; ++i) {
      Json q = Json::object();
      q.obj["id"] = Json::integer(i + 1);
      q.obj["question"] = Json::text(questions[i]);
      arr.arr.push_back(q);
    }
    return jsonResponse(200, arr);
  }

  if (path == "/api/quizzes/results") {
    if (method == "GET") {
      Json arr = Json::array();
      for (const auto& row : db().query("SELECT * FROM quiz_results ORDER BY id DESC"))
        arr.arr.push_back(rowToJson(row, {"id", "score", "total"}));
      return jsonResponse(200, arr);
    }
    if (method == "POST") {
      Json body;
      if (!JsonParser(req.body).parse(body)) return errorResponse(400, "Invalid JSON");
      long long score = body.intOr("score");
      long long total = body.intOr("total", 5);
      db().exec("INSERT INTO quiz_results (score,total,taken_at) VALUES (" +
                std::to_string(score) + "," + std::to_string(total) + ",'" + timestamp() + "')");
      Json j = Json::object();
      j.obj["message"] = Json::text("Quiz result saved");
      return jsonResponse(201, j);
    }
  }

  if (path == "/api/progress" && method == "GET") {
    int pledgeCount = 0, completed = 0, challengesDone = 0, quizBest = 0;
    for (const auto& r : db().query("SELECT COUNT(*) AS c FROM pledges")) pledgeCount = atoi(r.at("c").c_str());
    for (const auto& r : db().query("SELECT COUNT(*) AS c FROM pledges WHERE status='completed'")) completed = atoi(r.at("c").c_str());
    for (const auto& r : db().query("SELECT COUNT(*) AS c FROM challenges WHERE done=1")) challengesDone = atoi(r.at("c").c_str());
    for (const auto& r : db().query("SELECT COALESCE(MAX(score),0) AS m FROM quiz_results")) quizBest = atoi(r.at("m").c_str());
    Json j = Json::object();
    j.obj["pledge_count"] = Json::integer(pledgeCount);
    j.obj["completed_pledges"] = Json::integer(completed);
    j.obj["challenges_done"] = Json::integer(challengesDone);
    j.obj["quiz_best"] = Json::integer(quizBest);
    return jsonResponse(200, j);
  }

  return errorResponse(404, "Endpoint not found");
}

}  // namespace pledora
