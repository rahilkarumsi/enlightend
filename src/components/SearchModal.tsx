import { useEffect, useMemo, useRef, useState } from "react";
import { useNavigate } from "react-router-dom";
import { api } from "../api";
import { getAllGlossaryTerms, type GlossaryEntry } from "../glossary";
import { markStoryTransition } from "../storyTransition";
import type { Character, Story } from "../types";

interface SearchModalProps {
  isOpen: boolean;
  onClose: () => void;
}

type FacetType = "all" | "stories" | "characters" | "concepts" | "avatars" | "tapasya" | "war";

interface FacetOption {
  key: FacetType;
  label: string;
}

const FACETS: FacetOption[] = [
  { key: "all", label: "All" },
  { key: "stories", label: "Stories" },
  { key: "characters", label: "Characters" },
  { key: "concepts", label: "Concepts" },
  { key: "avatars", label: "Avatars" },
  { key: "tapasya", label: "Tapasya & Boons" },
  { key: "war", label: "Dharma & War" },
];

export default function SearchModal({ isOpen, onClose }: SearchModalProps) {
  const navigate = useNavigate();
  const [query, setQuery] = useState("");
  const [activeFacet, setActiveFacet] = useState<FacetType>("all");
  const [stories, setStories] = useState<Story[]>([]);
  const [characters, setCharacters] = useState<Character[]>([]);
  const [selectedIndex, setSelectedIndex] = useState(0);
  const inputRef = useRef<HTMLInputElement>(null);

  // Load catalog on first open
  useEffect(() => {
    if (isOpen) {
      if (stories.length === 0) {
        api.stories().then(setStories).catch(() => {});
      }
      if (characters.length === 0) {
        fetch("/api/characters", { credentials: "include" })
          .then((r) => r.json())
          .then(setCharacters)
          .catch(() => {});
      }
      setTimeout(() => inputRef.current?.focus(), 50);
    } else {
      setQuery("");
      setSelectedIndex(0);
    }
  }, [isOpen, stories.length, characters.length]);

  // Escape key listener
  useEffect(() => {
    if (!isOpen) return;
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.preventDefault();
        onClose();
      }
    };
    window.addEventListener("keydown", handleKeyDown);
    return () => window.removeEventListener("keydown", handleKeyDown);
  }, [isOpen, onClose]);

  const allGlossary = useMemo(() => getAllGlossaryTerms(), []);

  const results = useMemo(() => {
    const q = query.trim().toLowerCase();

    // 1. Filter Stories
    let matchedStories = stories.filter((s) => {
      if (activeFacet === "characters" || activeFacet === "concepts") return false;
      if (activeFacet === "avatars") {
        const text = `${s.title} ${s.description} ${s.epic}`.toLowerCase();
        return (
          text.includes("avatar") ||
          text.includes("krishna") ||
          text.includes("ram") ||
          text.includes("matsya") ||
          text.includes("kurma") ||
          text.includes("varaha") ||
          text.includes("narasimha") ||
          text.includes("vamana")
        );
      }
      if (activeFacet === "tapasya") {
        const text = `${s.title} ${s.description}`.toLowerCase();
        return (
          text.includes("tapas") ||
          text.includes("boon") ||
          text.includes("curse") ||
          text.includes("austerit")
        );
      }
      if (activeFacet === "war") {
        const text = `${s.title} ${s.description} ${s.epic}`.toLowerCase();
        return text.includes("war") || text.includes("battle") || text.includes("kurukshetra") || text.includes("lanka");
      }
      if (!q) return false;
      return (
        s.title.toLowerCase().includes(q) ||
        s.description.toLowerCase().includes(q) ||
        s.epic.toLowerCase().includes(q) ||
        s.section.toLowerCase().includes(q)
      );
    });

    // 2. Filter Characters
    let matchedCharacters = characters.filter((c) => {
      if (
        activeFacet === "stories" ||
        activeFacet === "concepts" ||
        activeFacet === "war" ||
        activeFacet === "tapasya"
      ) {
        return false;
      }
      if (activeFacet === "avatars") {
        return (
          c.role.toLowerCase().includes("avatar") ||
          c.dharma.toLowerCase().includes("avatar") ||
          c.name.toLowerCase().includes("krishna") ||
          c.name.toLowerCase().includes("ram")
        );
      }
      if (!q) return false;
      return (
        c.name.toLowerCase().includes(q) ||
        c.aliases.some((a) => a.toLowerCase().includes(q)) ||
        c.role.toLowerCase().includes(q)
      );
    });

    // 3. Filter Concepts
    let matchedConcepts = allGlossary.filter((g) => {
      if (
        activeFacet === "stories" ||
        activeFacet === "characters" ||
        activeFacet === "avatars" ||
        activeFacet === "war"
      ) {
        return false;
      }
      if (activeFacet === "tapasya") {
        return g.id === "tapasya" || g.id === "samadhi" || g.id === "yajna";
      }
      if (!q) return false;
      return (
        g.term.toLowerCase().includes(q) ||
        g.sanskrit.includes(q) ||
        g.definition.toLowerCase().includes(q) ||
        g.aliases.some((a) => a.toLowerCase().includes(q))
      );
    });

    // Default top suggestions when query is empty but facet is selected
    if (!q) {
      if (activeFacet === "avatars" || activeFacet === "tapasya" || activeFacet === "war") {
        return {
          stories: matchedStories.slice(0, 5),
          characters: matchedCharacters.slice(0, 3),
          concepts: matchedConcepts.slice(0, 3),
        };
      }
      return { stories: [], characters: [], concepts: [] };
    }

    return {
      stories: matchedStories.slice(0, 5),
      characters: matchedCharacters.slice(0, 4),
      concepts: matchedConcepts.slice(0, 3),
    };
  }, [query, activeFacet, stories, characters, allGlossary]);

  const flatItems = useMemo(() => {
    const list: Array<
      | { type: "story"; item: Story }
      | { type: "character"; item: Character }
      | { type: "concept"; item: GlossaryEntry }
    > = [];
    results.stories.forEach((s) => list.push({ type: "story", item: s }));
    results.characters.forEach((c) => list.push({ type: "character", item: c }));
    results.concepts.forEach((g) => list.push({ type: "concept", item: g }));
    return list;
  }, [results]);

  const handleSelect = (idx: number) => {
    const target = flatItems[idx];
    if (!target) return;
    onClose();
    if (target.type === "story") {
      markStoryTransition();
      navigate(`/story/${target.item.id}`, { viewTransition: true });
    } else if (target.type === "character") {
      navigate(`/character/${target.item.id}`, { viewTransition: true });
    }
  };

  const handleInputKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === "ArrowDown") {
      e.preventDefault();
      setSelectedIndex((i) => (i + 1 < flatItems.length ? i + 1 : 0));
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      setSelectedIndex((i) => (i - 1 >= 0 ? i - 1 : flatItems.length - 1));
    } else if (e.key === "Enter") {
      e.preventDefault();
      if (flatItems.length > 0) {
        handleSelect(selectedIndex);
      }
    }
  };

  if (!isOpen) return null;

  return (
    <div className="search-backdrop" onClick={onClose} role="presentation">
      <div
        className="search-dialog enter"
        onClick={(e) => e.stopPropagation()}
        role="dialog"
        aria-label="Search stories, characters, and dharmic concepts"
      >
        {/* Search Input */}
        <div className="search-input-wrap">
          <span className="search-input-icon" aria-hidden="true">
            🔍
          </span>
          <input
            ref={inputRef}
            type="search"
            className="search-input"
            placeholder="Search stories, characters, or sacred concepts…"
            value={query}
            onChange={(e) => {
              setQuery(e.target.value);
              setSelectedIndex(0);
            }}
            onKeyDown={handleInputKeyDown}
            aria-autocomplete="list"
          />
          <kbd className="search-esc-kbd" onClick={onClose} title="Close search">
            ESC
          </kbd>
        </div>

        {/* Facet pills */}
        <div className="search-facets" role="tablist" aria-label="Search filters">
          {FACETS.map((f) => (
            <button
              key={f.key}
              type="button"
              role="tab"
              aria-selected={activeFacet === f.key}
              className={`search-facet-pill ${activeFacet === f.key ? "search-facet-pill--active" : ""}`}
              onClick={() => {
                setActiveFacet(f.key);
                setSelectedIndex(0);
              }}
            >
              {f.label}
            </button>
          ))}
        </div>

        {/* Results List */}
        <div className="search-results">
          {flatItems.length === 0 ? (
            <div className="search-empty">
              {query.trim().length > 0 ? (
                <p>No sacred narratives or concepts matched "{query}".</p>
              ) : (
                <p>Type to discover characters, stories, celestial astras, and philosophy.</p>
              )}
            </div>
          ) : (
            <ul className="search-results-list">
              {flatItems.map((entry, idx) => {
                const isSelected = selectedIndex === idx;
                if (entry.type === "story") {
                  return (
                    <li key={`s-${entry.item.id}`}>
                      <button
                        type="button"
                        className={`search-result-row ${isSelected ? "search-result-row--selected" : ""}`}
                        onClick={() => handleSelect(idx)}
                      >
                        <div className="search-result-meta">
                          <span className="search-result-kind">STORY · {entry.item.epic}</span>
                          <span className="search-result-title">{entry.item.title}</span>
                          <span className="search-result-sub">{entry.item.description}</span>
                        </div>
                        <span className="search-result-arrow">→</span>
                      </button>
                    </li>
                  );
                }
                if (entry.type === "character") {
                  return (
                    <li key={`c-${entry.item.id}`}>
                      <button
                        type="button"
                        className={`search-result-row ${isSelected ? "search-result-row--selected" : ""}`}
                        onClick={() => handleSelect(idx)}
                      >
                        <div className="search-result-meta">
                          <span className="search-result-kind">CHARACTER</span>
                          <span className="search-result-title">{entry.item.name}</span>
                          <span className="search-result-sub">{entry.item.role}</span>
                        </div>
                        <span className="search-result-arrow">→</span>
                      </button>
                    </li>
                  );
                }
                if (entry.type === "concept") {
                  return (
                    <li key={`g-${entry.item.id}`}>
                      <button
                        type="button"
                        className={`search-result-row ${isSelected ? "search-result-row--selected" : ""}`}
                        onClick={() => handleSelect(idx)}
                      >
                        <div className="search-result-meta">
                          <span className="search-result-kind">
                            CONCEPT · {entry.item.category.toUpperCase()}
                          </span>
                          <span className="search-result-title">
                            {entry.item.term} ·{" "}
                            <span className="search-result-sanskrit">{entry.item.sanskrit}</span>
                          </span>
                          <span className="search-result-sub">{entry.item.definition}</span>
                        </div>
                        <span className="search-result-arrow">→</span>
                      </button>
                    </li>
                  );
                }
                return null;
              })}
            </ul>
          )}
        </div>
      </div>
    </div>
  );
}
