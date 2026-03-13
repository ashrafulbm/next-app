"use client";

import { useState } from 'react';

export default function LikeButton() {
  const [likes, setLikes] = useState(0);

  return (
    <button
      onClick={() => setLikes(likes + 1)}
      className="px-4 py-2 mt-4 text-white bg-blue-600 rounded hover:bg-blue-700 transition-colors"
    >
      Like ({likes})
    </button>
  );
}