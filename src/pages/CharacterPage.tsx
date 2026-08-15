import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { api } from "../api";
import type { CharacterDetail } from "../types";

export default function CharacterPage() {
  const { characterId } = useParams();
  const [character, setCharacter] = useState<CharacterDetail | null>(null);
  const [error, setError] = useState(false);

  useEffect(() => {
    if (!characterId) return;
    setCharacter(null);
    api.character(characterId).then(setCharacter).catch(() => setError(true));
    window.scrollTo(0, 0);
  }, [characterId]);

  if (error) return <div className="page status">Character not found.</div>;
  if (!character) return <div className="page status">Loading…</div>;

  return (
    <div className="page">
      <nav className="breadcrumb">
        <Link to="/">← Library</Link>
      </nav>

      <header className="character-header">
        <h1>{character.name}</h1>
        {character.aliases.length > 0 && (
          <p className="character-aliases">
            Also known as {character.aliases.join(", ")}
          </p>
        )}
        <p className="character-role">{character.role}</p>
      </header>

      <aside className="dharma-card">
        <h2 className="significance-heading">Dharma</h2>
        <p>{character.dharma}</p>
      </aside>

      <section>
        <h2 className="section-heading">About</h2>
        <p className="character-bio">{character.bio}</p>
      </section>

      {character.stories.length > 0 && (
        <section>
          <h2 className="section-heading">Appears in</h2>
          <ul className="linked-story-list">
            {character.stories.map((s) => (
              <li key={s.id}>
                <Link className="chapter-row" to={`/story/${s.id}`}>
                  <span className="chapter-row-seq">{s.sequence}</span>
                  <span className="chapter-row-title">{s.title}</span>
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}

      {character.relatedCharacters.length > 0 && (
        <section>
          <h2 className="section-heading">Related characters</h2>
          <ul className="character-chips">
            {character.relatedCharacters.map((c) => (
              <li key={c.id}>
                <Link className="chip" to={`/character/${c.id}`}>
                  {c.name}
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}
    </div>
  );
}
