import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { api } from "../api";
import type { CharacterDetail } from "../types";
import { markStoryTransition } from "../storyTransition";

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

  if (error)
    return (
      <div className="page status status--error enter">
        Character not found.
      </div>
    );
  if (!character)
    return (
      <div className="page" role="status" aria-busy="true">
        <span className="sr-only">Loading the character…</span>
        <div aria-hidden="true">
          <div className="skel skel-line" style={{ width: "5rem", height: "0.9rem" }} />
          <div
            className="skel skel-line"
            style={{ width: "50%", height: "1.7rem", marginTop: "1.6rem" }}
          />
          <div
            className="skel skel-block"
            style={{ height: "4.5rem", marginTop: "1.4rem" }}
          />
          <div
            style={{
              marginTop: "1.6rem",
              display: "flex",
              flexDirection: "column",
              gap: "0.6rem",
            }}
          >
            {Array.from({ length: 4 }).map((_, i) => (
              <div key={i} className="skel skel-line" />
            ))}
          </div>
        </div>
      </div>
    );

  return (
    <div className="page">
      <nav className="breadcrumb">
        <Link to="/" viewTransition>← Library</Link>
      </nav>

      <header className="character-header enter">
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
                <Link
      className="chapter-row"
      to={`/story/${s.id}`}
      viewTransition
      onClick={markStoryTransition}
    >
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
                <Link className="chip" to={`/character/${c.id}`} viewTransition>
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
