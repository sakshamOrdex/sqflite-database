import 'package:database/data/dbhelper.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Map<String, dynamic>> allNotes = [];
  Dbhelper? dbRef;
  TextEditingController titleControl = TextEditingController();
  TextEditingController descControl = TextEditingController();

  @override
  void initState() {
    super.initState();
    dbRef = Dbhelper.getInstance();
    getNotes();
  }

  void getNotes() async {
    allNotes = await dbRef!.showAllNotes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notes App")),
      body: allNotes.isNotEmpty
          ? ListView.builder(
              itemCount: allNotes.length,
              itemBuilder: (_, index) {
                return ListTile(
                  leading: Text(
                    allNotes[index][Dbhelper.COLUMN_NOTE_SR].toString(),
                  ),
                  title: Text(allNotes[index][Dbhelper.COLUMN_NOTE_TITLE]),
                  subtitle: Text(allNotes[index][Dbhelper.COLUMN_NOTE_DESC]),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(onPressed: () {}, icon: Icon(Icons.edit)),
                      SizedBox(width: 10),
                      IconButton(onPressed: () {}, icon: Icon(Icons.delete)),
                    ],
                  ),
                );
              },
            )
          : Center(child: Text("No notes yet!")),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          showModalBottomSheet(
            context: context,
            builder: (context) {
              return getBottomSheet();
            },
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget getBottomSheet() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15),
      child: Column(
        children: [
          Text(
            "Add Note",
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 30),
          TextField(
            controller: titleControl,
            decoration: InputDecoration(
              label: Text("Title"),
              hintText: "Enter title here...",
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          SizedBox(height: 15),
          TextField(
            maxLines: 4,
            controller: descControl,
            decoration: InputDecoration(
              label: Text("Description"),
              hintText: "Enter description here...",
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            // decoration: BoxDecoration(
            //   borderRadius: BorderRadius.circular(5)
            // ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusGeometry.circular(5),
                  side: BorderSide(width: 1, color: Colors.blueGrey),
                ),
              ),
              onPressed: () async {
                bool check = await dbRef!.addNote(
                  mTitle: titleControl.text.toString(),
                  mDesc: descControl.text.toString(),
                );
                if (check) {
                  getNotes();
                  Navigator.pop(context);
                }
              },
              child: Text(
                "Add",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
