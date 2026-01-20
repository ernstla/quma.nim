import unittest

import quma/args
import quma/params

suite "mogrify":
  test "replaces ? placeholders with quoted values":
    let sql = "SELECT * FROM users WHERE id = ? AND name = ?"
    let values = @[toArgValue(42), toArgValue("Alice")]
    let result = mogrify(sql, values)
    check result == "SELECT * FROM users WHERE id = 42 AND name = 'Alice'"

  test "replaces $n placeholders with quoted values":
    let sql = "SELECT * FROM users WHERE id = $1 AND name = $2"
    let values = @[toArgValue(42), toArgValue("Alice")]
    let result = mogrify(sql, values)
    check result == "SELECT * FROM users WHERE id = 42 AND name = 'Alice'"

  test "handles $n placeholders in any order":
    let sql = "SELECT * FROM users WHERE name = $2 AND id = $1"
    let values = @[toArgValue(42), toArgValue("Alice")]
    let result = mogrify(sql, values)
    check result == "SELECT * FROM users WHERE name = 'Alice' AND id = 42"

  test "handles repeated $n placeholders":
    let sql = "SELECT $1, $1, $2"
    let values = @[toArgValue(1), toArgValue(2)]
    let result = mogrify(sql, values)
    check result == "SELECT 1, 1, 2"

  test "quotes null as NULL":
    let sql = "INSERT INTO t VALUES (?)"
    let values = @[nullArgValue()]
    let result = mogrify(sql, values)
    check result == "INSERT INTO t VALUES (NULL)"

  test "quotes int without quotes":
    let sql = "SELECT ?"
    let values = @[toArgValue(123)]
    let result = mogrify(sql, values)
    check result == "SELECT 123"

  test "quotes float without quotes":
    let sql = "SELECT ?"
    let values = @[toArgValue(3.14)]
    let result = mogrify(sql, values)
    check result == "SELECT 3.14"

  test "quotes bool as 1 or 0":
    let sql = "SELECT ?, ?"
    let values = @[toArgValue(true), toArgValue(false)]
    let result = mogrify(sql, values)
    check result == "SELECT 1, 0"

  test "quotes string with single quotes":
    let sql = "SELECT ?"
    let values = @[toArgValue("hello")]
    let result = mogrify(sql, values)
    check result == "SELECT 'hello'"

  test "escapes single quotes in strings":
    let sql = "SELECT ?"
    let values = @[toArgValue("it's a test")]
    let result = mogrify(sql, values)
    check result == "SELECT 'it''s a test'"

  test "handles empty string":
    let sql = "SELECT ?"
    let values = @[toArgValue("")]
    let result = mogrify(sql, values)
    check result == "SELECT ''"

  test "handles sql with no placeholders":
    let sql = "SELECT 1"
    let values: seq[ArgValue] = @[]
    let result = mogrify(sql, values)
    check result == "SELECT 1"

  test "handles complex query with mixed types":
    let sql = "INSERT INTO users (id, name, active, score) VALUES (?, ?, ?, ?)"
    let values =
      @[toArgValue(1), toArgValue("Bob's Place"), toArgValue(true), toArgValue(98.5)]
    let result = mogrify(sql, values)
    check result ==
      "INSERT INTO users (id, name, active, score) VALUES (1, 'Bob''s Place', 1, 98.5)"
