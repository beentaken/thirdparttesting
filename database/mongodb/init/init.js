db = db.getSiblingDB("mongodb_test");

db.createCollection("employees");

db.employees.insertMany([
    {
        id: 1,
        name: "John",
        department: "IT"
    },
    {
        id: 2,
        name: "Mary",
        department: "HR"
    }
]);

print("MongoDB initialization completed");


// MongoDB test data for the 5 MongoDB questions (rebuilt from the screenshots).
// Run with:  mongosh < mongodb_test_data.js     (or: mongosh --file mongodb_test_data.js)
// Each question gets its own database because three of them use a collection called "students".

// ===== Q1: Aggregation Pipeline  (db: agg_test) =====
const agg = db.getSiblingDB("agg_test");
agg.students.drop();
agg.students.insertMany([
  { name: "Adam",   stream: "Biology",    college: "NYU",     score: 71 },
  { name: "Bob",    stream: "Maths",      college: "NYU",     score: 69 },
  { name: "Mary",   stream: "Psychology", college: "MIT",     score: 88 },
  { name: "Mario",  stream: "Chemistry",  college: "MIT",     score: 97 },
  { name: "Berlin", stream: "Mechanical", college: "ASU",     score: 48 },
  { name: "Martin", stream: "Civil",      college: "BYU",     score: 78 },
  { name: "John",   stream: "Maths",      college: "NYU",     score: 68 },
  { name: "Jane",   stream: "Electrical", college: "ASU",     score: 66 },
  { name: "Kareem", stream: "Civil",      college: "BYU",     score: 99 },
  { name: "Paul",   stream: "Automotive", college: "Central", score: 100 }
]);
printjson(agg.students.aggregate([
  { $group: {
      _id: { college: "$college", stream: "$stream" },
      highest_score: { $max: "$score" },
      first_name: { $first: "$name" },
      top_students: { $sum: 1 }
  }}
]).toArray());
// Expected: 8 groups. NYU/Maths -> highest 69, first Bob, top_students 2
//                     BYU/Civil -> highest 99, first Martin, top_students 2
//                     every other group has top_students 1
// ($group output order is not guaranteed.)

// ===== Q2: Indexes  (db: idx_test) =====
const idx = db.getSiblingDB("idx_test");
idx.customers.drop();
const docs = [];
const firsts = ["Adam","Bella","Chris","Dana","Eli"], lasts = ["Grant","Thom","Lee","Ray","Park"];
for (let i = 1; i <= 50000; i++) {
  docs.push({ _id: i,
              Name: { "First Name": firsts[i % 5], "Last Name": lasts[i % 5 === 0 ? 1 : (i % 4)] },
              Age: 18 + (i % 50) });
}
idx.customers.insertMany(docs);
idx.customers.createIndex({ "Name.Last Name": 1, "Name.First Name": 1 }, { name: "LastNameCompoundIndex" });
idx.customers.createIndex({ "Name.First Name": 1, "Name.Last Name": 1 }, { name: "FirstNameCompoundIndex" });
const q = () => idx.customers.find(
  { "Name.Last Name": "Thom" },
  { _id: 0, "Name.First Name": 1, "Name.Last Name": 1 }
).sort({ "Name.Last Name": 1 });
const e1 = q().hint("LastNameCompoundIndex").explain("executionStats").executionStats;
const e2 = q().hint("FirstNameCompoundIndex").explain("executionStats").executionStats;
print("Index1 (Last,First): keys examined =", e1.totalKeysExamined, " time(ms) =", e1.executionTimeMillis);
print("Index2 (First,Last): keys examined =", e2.totalKeysExamined, " time(ms) =", e2.executionTimeMillis);
// Expected: Index1 examines only the "Thom" keys (seek + covered + already sorted).
//           Index2 scans every index key and needs an extra in-memory sort -> t1 is much less than t2.

// ===== Q3: Transactions  (db: txn_test) =====
// NOTE: transactions need a replica set (e.g. mongosh --host rs0 ... or a local 1-node replica set).
const txn = db.getSiblingDB("txn_test");
txn.students.drop();
txn.students.insertMany([
  { _id: 1, name: "Adam" }, { _id: 2, name: "Chris" },
  { _id: 3, name: "Mike" }, { _id: 4, name: "Joey" }
]);
/* Run this in "client1" (one mongosh), keep it open and uncommitted:
var session = db.getMongo().startSession()
session.startTransaction({ readConcern: { level: "snapshot" }, writeConcern: { w: "majority" } })
var students = session.getDatabase("txn_test").getCollection("students")
students.insertOne({ _id: 5, name: "Mary" })
students.find()      // client1 sees 5 docs (Mary included)

   Then in "client2" (another mongosh):
db.getSiblingDB("txn_test").students.find()   // client2 sees only 4 docs (no Mary)
   Finally: session.commitTransaction() in client1, and client2 will now see 5 docs. */

// ===== Q4: View and Aggregation  (db: view_test) =====
const vw = db.getSiblingDB("view_test");
vw.internalCredit.drop();
vw.students.drop();
vw.students.insertMany([
  { _id: 1, name: "Adam",  credit: { internal: 3, external: 3 }, stream: "Bio" },
  { _id: 2, name: "Mark",  credit: { internal: 2, external: 3 }, stream: "Maths" },
  { _id: 3, name: "Rohit", credit: { internal: 3, external: 2 }, stream: "Bio" }   // external value was cut off in the photo
]);
vw.createView("internalCredit", "students", [
  { $project: { internal: "$credit.internal", stream: 1 } }
]);
printjson(vw.internalCredit.aggregate([{ $sortByCount: "$stream" }]).toArray());
// Expected: [ { _id: "Bio", count: 2 }, { _id: "Maths", count: 1 } ]

// ===== Q5: Querying Embedded Documents  (db: emb_test) =====
const emb = db.getSiblingDB("emb_test");
emb.products.drop();
emb.products.insertMany([
  { _id: 1, brand: "brand1", inventory: [
      { product: "car", quantity_in_stock: 23 },
      { product: "bicycle", quantity_in_stock: 135 },
      { product: "mobile", quantity_in_stock: 98 } ] },
  { _id: 2, brand: "brand2", inventory: [
      { product: "car", quantity_in_stock: 97 },
      { product: "mobile", quantity_in_stock: 29 },
      { product: "toy", quantity_in_stock: 130 } ] },
  { _id: 3, brand: "brand3", inventory: [
      { product: "mobile", quantity_in_stock: 76 },
      { product: "headphone", quantity_in_stock: 150 },
      { product: "watch", quantity_in_stock: 40 } ] }
]);
print("CORRECT ($elemMatch):");
printjson(emb.products.find({ inventory: { $elemMatch: { product: "car", quantity_in_stock: { $gte: 90 } } } }).toArray());
print("WRONG (dot notation, matches brand1 too because bicycle=135):");
printjson(emb.products.find({ "inventory.product": "car", "inventory.quantity_in_stock": { $gte: 90 } }).toArray());
// Expected: the $elemMatch query returns only brand2 (_id 2).