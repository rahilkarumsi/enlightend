import { useEffect, useMemo, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { api } from "../api";
import type { CharacterDetail, RelatedCharacter } from "../types";
import { markStoryTransition } from "../storyTransition";
import LineageConstellation from "../components/LineageConstellation";
import ScripturalConcordanceCard from "../components/ScripturalConcordanceCard";
import { getConcordanceForCharacter } from "../concordance";

const KIND_ORDER: { key: string; title: string }[] = [
  { key: "family", title: "Family" },
  { key: "devotion", title: "Teachers & Devotion" },
  { key: "bond", title: "Allies & Companions" },
  { key: "rivalry", title: "Rivals & Foes" },
  { key: "divine", title: "Divine & Manifestations" },
];

export default function CharacterPage() {
  const { characterId } = useParams();
  const [character, setCharacter] = useState<CharacterDetail | null>(null);
  const [error, setError] = useState(false);
  const [relationViewMode, setRelationViewMode] = useState<"constellation" | "genealogy">(
    "constellation",
  );

  const relationGroups = useMemo(() => {
    if (!character?.relatedCharacters) return [];
    const byKind: Record<string, RelatedCharacter[]> = {};
    for (const rel of character.relatedCharacters) {
      const k = rel.kind ?? "bond";
      if (!byKind[k]) byKind[k] = [];
      byKind[k].push(rel);
    }
    return KIND_ORDER.map((order) => ({
      title: order.title,
      relations: byKind[order.key] ?? [],
    })).filter((g) => g.relations.length > 0);
  }, [character?.relatedCharacters]);

  useEffect(() => {
    if (!characterId) return;
    setCharacter(null);
    api.character(characterId).then(setCharacter).catch(() => setError(true));
    window.scrollTo(0, 0);
  }, [characterId]);

  const concordanceThreads = useMemo(
    () => (character ? getConcordanceForCharacter(character.id) : []),
    [character],
  );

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
        <section className="relations-section">
          <div className="relations-header-row">
            <h2 className="section-heading" style={{ margin: 0 }}>
              Relations
            </h2>
            <div className="relation-view-toggle" role="group" aria-label="Relations view mode">
              <button
                type="button"
                className={`relation-view-btn ${
                  relationViewMode === "constellation" ? "relation-view-btn--active" : ""
                }`}
                onClick={() => setRelationViewMode("constellation")}
                aria-pressed={relationViewMode === "constellation"}
              >
                Constellation
              </button>
              <button
                type="button"
                className={`relation-view-btn ${
                  relationViewMode === "genealogy" ? "relation-view-btn--active" : ""
                }`}
                onClick={() => setRelationViewMode("genealogy")}
                aria-pressed={relationViewMode === "genealogy"}
              >
                Genealogy
              </button>
            </div>
          </div>

          {relationViewMode === "constellation" ? (
            <LineageConstellation
              centralCharacter={character}
              relations={character.relatedCharacters}
            />
          ) : (
            <div className="genealogy-groups enter">
              {relationGroups.map((group) => (
                <div key={group.title} className="genealogy-group">
                  <h3 className="genealogy-group-title">{group.title.toUpperCase()}</h3>
                  <div className="genealogy-card">
                    {group.relations.map((rel) => (
                      <Link
                        key={rel.id}
                        to={`/character/${rel.id}`}
                        className="genealogy-row"
                        viewTransition
                      >
                        <div className="genealogy-row-main">
                          <span className="genealogy-row-name">{rel.name}</span>
                          {rel.as && <span className="genealogy-row-as">{rel.as}</span>}
                        </div>
                        <span className="genealogy-row-arrow" aria-hidden="true">
                          →
                        </span>
                      </Link>
                    ))}
                  </div>
                </div>
              ))}
            </div>
          )}
        </section>
      )}

      {concordanceThreads.length > 0 && (
        <section className="concordance-section" style={{ marginTop: "2rem" }}>
          <h2 className="section-heading">Scriptural Concordance & Lineage</h2>
          <div className="concordance-list">
            {concordanceThreads.map((thread) => (
              <ScripturalConcordanceCard
                key={thread.id}
                thread={thread}
              />
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
