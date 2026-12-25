#pragma once
#include <map>
#include <string>
#include <vector>
#include "../third_party/sqlite3.h"

namespace pledora {

class Database {
 public:
  explicit Database(const std::string& path);
  ~Database();
  bool exec(const std::string& sql);
  std::vector<std::map<std::string, std::string>> query(const std::string& sql);
  long long lastInsertRowid() const;
  static std::string escape(const std::string& s);
 private:
  sqlite3* db_ = nullptr;
  void initialize();
  void seed();
};

}  // namespace pledora
