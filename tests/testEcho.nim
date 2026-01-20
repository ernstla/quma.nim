import std/os
import unittest

import quma

suite "echo mode":
  test "initDatabase with echo=true creates database successfully":
    let db = initDatabase("sqlite:///:memory:", echo = true)
    check db.echo == true

  test "initDatabase with echo=false (default) creates database successfully":
    let db = initDatabase("sqlite:///:memory:")
    check db.echo == false

  test "exec with echo=true runs without error":
    let db = initDatabase("sqlite:///:memory:", echo = true)
    let cur = db.cursor()
    # This should print to stdout but not raise
    cur.exec("SELECT 1")
    cur.close()

  test "exec with bind values and echo=true runs without error":
    let db = initDatabase("sqlite:///:memory:", echo = true)
    let cur = db.cursor()
    cur.exec("SELECT ?", [toArgValue(42)])
    cur.close()

  test "rawQuery with echo=true runs without error":
    let db = initDatabase("sqlite:///:memory:", echo = true)
    let cur = db.cursor()
    let rows = cur.rawQuery("SELECT 1")
    check rows.len == 1
    cur.close()

  test "rawQuery with bind values and echo=true runs without error":
    let db = initDatabase("sqlite:///:memory:", echo = true)
    let cur = db.cursor()
    let rows = cur.rawQuery("SELECT ?", [toArgValue("hello")])
    check rows.len == 1
    check rows[0][0] == "hello"
    cur.close()

  test "script execution with echo=true runs without error":
    let sqlDir = joinPath(getCurrentDir(), "tests/fixtures/sql/sqlite")
    let store = initFsScriptStore([sqlDir])
    let db = initDatabase("sqlite:///:memory:", store, echo = true)
    let cur = db.cursor()

    cur.exec("create table users(id int, name text)")
    cur.exec("insert into users(id, name) values (1, 'Ada')")

    # Execute a script with echo enabled
    let rows = cur.users.getById(id = 1, name = "Ada").all()
    check rows.len == 1

    cur.close()
