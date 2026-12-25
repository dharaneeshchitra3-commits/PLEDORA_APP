#pragma once
#include <map>
#include <string>
#include <vector>
#include <sstream>
#include <cstdlib>
#include <cstdio>

namespace pledora {

struct Json {
  enum Type { Null, Bool, Number, String, Array, Object } type = Null;
  bool b = false;
  double num = 0;
  std::string str;
  std::vector<Json> arr;
  std::map<std::string, Json> obj;

  static Json object() { Json j; j.type = Object; return j; }
  static Json array() { Json j; j.type = Array; return j; }
  static Json text(const std::string& s) { Json j; j.type = String; j.str = s; return j; }
  static Json integer(long long n) { Json j; j.type = Number; j.num = (double)n; return j; }
  static Json boolean(bool v) { Json j; j.type = Bool; j.b = v; return j; }

  const Json* get(const std::string& key) const {
    if (type != Object) return nullptr;
    auto it = obj.find(key);
    return it == obj.end() ? nullptr : &it->second;
  }
  std::string strOr(const std::string& key, const std::string& def = "") const {
    const Json* v = get(key);
    return (v && v->type == String) ? v->str : def;
  }
  long long intOr(const std::string& key, long long def = 0) const {
    const Json* v = get(key);
    return (v && v->type == Number) ? (long long)v->num : def;
  }

  std::string dump() const {
    switch (type) {
      case Null: return "null";
      case Bool: return b ? "true" : "false";
      case Number: {
        std::ostringstream os;
        if ((double)(long long)num == num) os << (long long)num;
        else os << num;
        return os.str();
      }
      case String: return quote(str);
      case Array: {
        std::string out = "[";
        for (size_t i = 0; i < arr.size(); ++i) {
          if (i) out += ",";
          out += arr[i].dump();
        }
        return out + "]";
      }
      case Object: {
        std::string out = "{";
        bool first = true;
        for (const auto& kv : obj) {
          if (!first) out += ",";
          first = false;
          out += quote(kv.first) + ":" + kv.second.dump();
        }
        return out + "}";
      }
    }
    return "null";
  }

  static std::string quote(const std::string& s) {
    std::string out = "\"";
    for (unsigned char c : s) {
      switch (c) {
        case '"': out += "\\\""; break;
        case '\\': out += "\\\\"; break;
        case '\n': out += "\\n"; break;
        case '\r': out += "\\r"; break;
        case '\t': out += "\\t"; break;
        default:
          if (c < 32) {
            char buf[8]; snprintf(buf, sizeof(buf), "\\u%04x", c);
            out += buf;
          } else out += (char)c;
      }
    }
    return out + "\"";
  }
};

class JsonParser {
  const std::string& s;
  size_t i = 0;
 public:
  explicit JsonParser(const std::string& src) : s(src) {}
  void ws() { while (i < s.size() && (s[i] == ' ' || s[i] == '\n' || s[i] == '\r' || s[i] == '\t')) ++i; }
  bool parse(Json& out) { ws(); if (!value(out)) return false; return true; }
 private:
  bool value(Json& out) {
    ws();
    if (i >= s.size()) return false;
    char c = s[i];
    if (c == '{') return object(out);
    if (c == '[') return array(out);
    if (c == '"') { out = Json::text(""); return string(out.str); }
    if (s.compare(i, 4, "true") == 0) { i += 4; out = Json::boolean(true); return true; }
    if (s.compare(i, 5, "false") == 0) { i += 5; out = Json::boolean(false); return true; }
    if (s.compare(i, 4, "null") == 0) { i += 4; out = Json(); return true; }
    return number(out);
  }
  bool string(std::string& out) {
    if (i >= s.size() || s[i] != '"') return false;
    ++i;
    while (i < s.size() && s[i] != '"') {
      if (s[i] == '\\' && i + 1 < s.size()) {
        ++i;
        switch (s[i]) {
          case 'n': out += '\n'; break;
          case 'r': out += '\r'; break;
          case 't': out += '\t'; break;
          case '"': out += '"'; break;
          case '\\': out += '\\'; break;
          case 'u': {
            if (i + 4 < s.size()) {
              unsigned cp = (unsigned)strtoul(s.substr(i + 1, 4).c_str(), nullptr, 16);
              if (cp < 128) out += (char)cp;
              i += 4;
            }
            break;
          }
          default: out += s[i];
        }
      } else out += s[i];
      ++i;
    }
    if (i >= s.size()) return false;
    ++i;
    return true;
  }
  bool number(Json& out) {
    size_t start = i;
    if (i < s.size() && (s[i] == '-' || s[i] == '+')) ++i;
    while (i < s.size() && ((s[i] >= '0' && s[i] <= '9') || s[i] == '.' || s[i] == 'e' || s[i] == 'E' || s[i] == '-' || s[i] == '+')) ++i;
    if (i == start) return false;
    out.type = Json::Number;
    out.num = atof(s.substr(start, i - start).c_str());
    return true;
  }
  bool array(Json& out) {
    ++i; out = Json::array(); ws();
    if (i < s.size() && s[i] == ']') { ++i; return true; }
    while (i < s.size()) {
      Json v;
      if (!value(v)) return false;
      out.arr.push_back(v);
      ws();
      if (i < s.size() && s[i] == ',') { ++i; continue; }
      if (i < s.size() && s[i] == ']') { ++i; return true; }
      return false;
    }
    return false;
  }
  bool object(Json& out) {
    ++i; out = Json::object(); ws();
    if (i < s.size() && s[i] == '}') { ++i; return true; }
    while (i < s.size()) {
      std::string key;
      if (!string(key)) return false;
      ws();
      if (i >= s.size() || s[i] != ':') return false;
      ++i;
      Json v;
      if (!value(v)) return false;
      out.obj[key] = v;
      ws();
      if (i < s.size() && s[i] == ',') { ++i; continue; }
      if (i < s.size() && s[i] == '}') { ++i; return true; }
      return false;
    }
    return false;
  }
};

}  // namespace pledora
