import client from "../lib/mongodb";
import LikeButton from "../components/LikeButton";
export const dynamic = "force-dynamic";

export default async function Home() {
  // 1. Connect to your local Mac database
  await client.connect();
  const db = client.db("my_simple_app");

  // 2. Fetch the albums you just manually inserted
  const albums = await db.collection("albums").find({}).toArray();

  return (
    <main className="p-10 font-sans">
      <h1 className="text-3xl font-bold mb-6">Linkin Park Albums</h1>
      <p className="text-gray-600 mb-6">Fetched directly from the local MongoDB instance!</p>

      {/* 3. Render the data */}
      <ul className="list-disc pl-5 mb-8">
        {albums.map((album) => (
          <li key={album._id.toString()} className="text-lg">
            <strong>{album.title}</strong> ({album.releaseYear})
          </li>
        ))}
      </ul>

      <hr className="my-6 border-gray-300" />

      <h2 className="text-xl font-semibold">Interactive Section</h2>
      <LikeButton />
    </main>
  );
}