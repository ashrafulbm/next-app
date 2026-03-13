import { MongoClient } from "mongodb";

if (!process.env.MONGODB_URI) {
  throw new Error('Invalid/Missing environment variable: "MONGODB_URI"');
}

const uri = process.env.MONGODB_URI;
// In production, it's best practice to cache this connection, 
// but this simple version works perfectly for our local setup.
const client = new MongoClient(uri);

export default client;