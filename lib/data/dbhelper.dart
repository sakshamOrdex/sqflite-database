import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class Dbhelper {
  ///singleton
  Dbhelper._();

  static Dbhelper getInstance() {
    return Dbhelper._();
  }

  /// Table name
  static final String TABLE_NAME = "note";
  static final String COLUMN_NOTE_SR = "s_no";
  static final String COLUMN_NOTE_TITLE = "title";
  static final String COLUMN_NOTE_DESC = "desc";

  Database? myDB;

  ///db open(path -> if exists then open else create)
  Future<Database> getDB() async {
    myDB = myDB ?? await openDB();
    return myDB!;

    // if (myDB != null) {
    //   return myDB!;
    // } else {
    //   myDB = await openDB();
    //   return myDB!;
    // }
  }

  Future<Database> openDB() async {
    Directory appDir = await getApplicationDocumentsDirectory();
    String dbPath = join(appDir.path, "note.db"); // note.db -> can be varied

    return await openDatabase(
      dbPath,
      onCreate: (db, version) {
        db.execute(
          "create table $TABLE_NAME ($COLUMN_NOTE_SR integer primary key autoincrement, $COLUMN_NOTE_TITLE text, $COLUMN_NOTE_DESC text)",
        );
      },
      version: 1,
    );
  }

  /// all queries

  /// insert
  Future<bool> addNote({required String mTitle, required String mDesc}) async {
    var db = await getDB();
    int rowEffected = await db.insert(TABLE_NAME, {
      COLUMN_NOTE_TITLE: mTitle,
      COLUMN_NOTE_DESC: mDesc,
    });

    return rowEffected > 0;
  }

  /// fetching
  Future<List<Map<String, dynamic>>> showAllNotes() async {
    var db = await getDB();
    List<Map<String, dynamic>> mData = await db.query(TABLE_NAME);
    return mData;
  }

  //update
  Future<bool> updateNote({
    required String title,
    required String desc,
    required int sno,
  }) async {
    var db = await getDB();
    int rowEffected = await db.update(TABLE_NAME, {
      COLUMN_NOTE_TITLE: title,
      COLUMN_NOTE_DESC: desc,
    }, where: "$COLUMN_NOTE_SR=$sno");
    return rowEffected > 0;
  }

  //delete
  Future<bool> deleteNote({required int sno}) async {
    var db = await getDB();
    int rowEffected = await db.delete(
      TABLE_NAME,
      where: "$COLUMN_NOTE_SR = ?",
      whereArgs: ["$sno"],
    );
    return rowEffected>0;
  }
}
