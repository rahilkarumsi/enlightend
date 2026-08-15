import { Fragment, useMemo } from "react";
import { Link } from "react-router-dom";
import type { CharacterRef } from "../types";

interface Props {
  text: string;
  characters: CharacterRef[];
  className?: string;
}

function escapeRegExp(s: string) {
  return s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

// Renders narrative text as paragraphs, turning character names (and their
// aliases) into links to the character page. Longest names match first so
// "Lakshman" wins over "Ram" inside overlapping candidates.
export default function LinkedText({ text, characters, className }: Props) {
  const { pattern, lookup } = useMemo(() => {
    const lookup = new Map<string, string>();
    for (const c of characters) {
      lookup.set(c.name.toLowerCase(), c.id);
      for (const alias of c.aliases) lookup.set(alias.toLowerCase(), c.id);
    }
    const names = [...lookup.keys()].sort((a, b) => b.length - a.length);
    const pattern = names.length
      ? new RegExp(`\\b(${names.map(escapeRegExp).join("|")})\\b`, "gi")
      : null;
    return { pattern, lookup };
  }, [characters]);

  const paragraphs = text.split(/\n\n+/);

  return (
    <div className={className}>
      {paragraphs.map((para, pi) => {
        if (!pattern) return <p key={pi}>{para}</p>;
        const parts = para.split(pattern);
        return (
          <p key={pi}>
            {parts.map((part, i) => {
              const id = lookup.get(part.toLowerCase());
              return id ? (
                <Link
                  key={i}
                  className="char-link"
                  to={`/character/${id}`}
                  viewTransition
                >
                  {part}
                </Link>
              ) : (
                <Fragment key={i}>{part}</Fragment>
              );
            })}
          </p>
        );
      })}
    </div>
  );
}
