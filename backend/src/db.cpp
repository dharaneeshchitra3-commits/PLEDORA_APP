#include "db.hpp"
#include "../third_party/sqlite3.h"
#include <iostream>

namespace pledora {

Database::Database(const std::string& path) {
  if (sqlite3_open(path.c_str(), &db_) != SQLITE_OK) {
    std::cerr << "Cannot open database: " << sqlite3_errmsg(db_) << "\n";
    db_ = nullptr;
    return;
  }
  initialize();
}

Database::~Database() {
  if (db_) sqlite3_close(db_);
}

void Database::initialize() {
  exec("CREATE TABLE IF NOT EXISTS pledges (id INTEGER PRIMARY KEY AUTOINCREMENT, category TEXT, title TEXT, commitment TEXT, status TEXT, created_at TEXT, updated_at TEXT)");
  exec("CREATE TABLE IF NOT EXISTS challenges (id INTEGER PRIMARY KEY, title TEXT, description TEXT, cadence TEXT, category TEXT, done INTEGER DEFAULT 0)");
  exec("CREATE TABLE IF NOT EXISTS resources (id INTEGER PRIMARY KEY, category TEXT, title TEXT, summary TEXT, detail TEXT, region TEXT)");
  exec("CREATE TABLE IF NOT EXISTS quiz_results (id INTEGER PRIMARY KEY AUTOINCREMENT, score INTEGER, total INTEGER, taken_at TEXT)");
  exec("CREATE TABLE IF NOT EXISTS notes (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, body TEXT, created_at TEXT)");
  exec("CREATE TABLE IF NOT EXISTS bookmarks (resource_id INTEGER PRIMARY KEY, created_at TEXT)");
  seed();
}

void Database::seed() {
  exec("INSERT OR IGNORE INTO challenges VALUES (1,'Speak 10 words in a heritage language','Greet a family member in your mother tongue today.','Daily','Languages',0)");
  exec("INSERT OR IGNORE INTO challenges VALUES (2,'Learn one craft motif','Sketch or research a traditional pattern.','Daily','Traditional Arts',0)");
  exec("INSERT OR IGNORE INTO challenges VALUES (3,'Cook a traditional dish','Prepare an ancestral recipe and write its story.','Daily','Food',0)");
  exec("INSERT OR IGNORE INTO challenges VALUES (4,'Share a heritage story','Tell a younger person a folk tale.','Weekly','Customs',0)");
  exec("INSERT OR IGNORE INTO challenges VALUES (5,'Visit or honour a monument','Visit or write about a heritage site.','Weekly','Monuments',0)");
  exec("INSERT OR IGNORE INTO challenges VALUES (6,'Document a festival tradition','Record a ritual, song or outfit.','Weekly','Festivals',0)");
  exec("INSERT OR IGNORE INTO resources VALUES (1,'Traditional Arts','Handloom & Weaving','Interlaced stories in every thread.','Handloom weaving carries region-specific motifs and natural dyes.','South Asia')");
  exec("INSERT OR IGNORE INTO resources VALUES (2,'Traditional Arts','Classical Dance Forms','Movement as living scripture.','Classical dances encode mythology and rhythm through mudras.','India')");
  exec("INSERT OR IGNORE INTO resources VALUES (3,'Languages','Oral Storytelling','The library that never wrote itself down.','Folk songs and proverbs preserve community memory.','Worldwide')");
  exec("INSERT OR IGNORE INTO resources VALUES (4,'Languages','Mother Tongue Revival','A language is a worldview.','Daily use and community classes keep languages alive.','Worldwide')");
  exec("INSERT OR IGNORE INTO resources VALUES (5,'Festivals','Harvest Festivals','Gratitude mapped to the calendar.','Seasonal festivals mark sowing and harvest with shared meals.','Worldwide')");
  exec("INSERT OR IGNORE INTO resources VALUES (6,'Monuments','Living Heritage Sites','Stone that remembers.','Responsible tourism and local stewardship protect monuments.','Worldwide')");
  exec("INSERT OR IGNORE INTO resources VALUES (7,'Food','Ancestral Kitchens','Recipes as heirlooms.','Traditional recipes carry migration histories.','Worldwide')");
  exec("INSERT OR IGNORE INTO resources VALUES (8,'Customs','Rites of Welcome','Hospitality as a cultural signature.','Greetings and communal rituals express respect.','Worldwide')");
}

bool Database::exec(const std::string& sql) {
  if (!db_) return false;
  char* err = nullptr;
  if (sqlite3_exec(db_, sql.c_str(), nullptr, nullptr, &err) != SQLITE_OK) {
    std::cerr << "SQL error: " << (err ? err : "unknown") << "\n";
    sqlite3_free(err);
    return false;
  }
  return true;
}

std::vector<std::map<std::string, std::string>> Database::query(const std::string& sql) {
  std::vector<std::map<std::string, std::string>> rows;
  if (!db_) return rows;
  sqlite3_stmt* stmt = nullptr;
  if (sqlite3_prepare_v2(db_, sql.c_str(), -1, &stmt, nullptr) != SQLITE_OK) return rows;
  while (sqlite3_step(stmt) == SQLITE_ROW) {
    std::map<std::string, std::string> row;
    for (int c = 0; c < sqlite3_column_count(stmt); ++c) {
      const unsigned char* text = sqlite3_column_text(stmt, c);
      row[sqlite3_column_name(stmt, c)] = text ? std::string((const char*)text) : "";
    }
    rows.push_back(row);
  }
  sqlite3_finalize(stmt);
  return rows;
}

long long Database::lastInsertRowid() const {
  return db_ ? sqlite3_last_insert_rowid(db_) : 0;
}

std::string Database::escape(const std::string& s) {
  std::string out;
  for (char c : s) {
    if (c == '\'') out += "''";
    else out += c;
  }
  return out;
}

}  // namespace pledora
