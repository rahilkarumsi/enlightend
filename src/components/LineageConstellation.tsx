import { useMemo, useState } from "react";
import { Link } from "react-router-dom";
import type { RelatedCharacter } from "../types";

interface LineageConstellationProps {
  centralCharacter: {
    id: string;
    name: string;
  };
  relations: RelatedCharacter[];
}

type FilterCategory = "all" | "family" | "devotion" | "bond" | "rivalry" | "divine";

interface CategoryMeta {
  key: FilterCategory;
  label: string;
  color: string;
}

const CATEGORIES: CategoryMeta[] = [
  { key: "all", label: "All", color: "var(--accent)" },
  { key: "family", label: "Family", color: "var(--saffron)" },
  { key: "devotion", label: "Devotion", color: "var(--saffron-text)" },
  { key: "bond", label: "Allies", color: "var(--ink-soft)" },
  { key: "rivalry", label: "Rivals", color: "var(--accent)" },
  { key: "divine", label: "Divine", color: "var(--saffron)" },
];

function categoryColor(kind?: string): string {
  switch (kind) {
    case "family":
      return "var(--saffron)";
    case "devotion":
      return "var(--saffron-text)";
    case "bond":
      return "var(--ink-soft)";
    case "rivalry":
      return "var(--accent)";
    case "divine":
      return "var(--saffron)";
    default:
      return "var(--accent)";
  }
}

function categoryTitle(kind?: string): string {
  switch (kind) {
    case "family":
      return "Family";
    case "devotion":
      return "Teachers & Devotion";
    case "bond":
      return "Allies & Companions";
    case "rivalry":
      return "Rivals & Foes";
    case "divine":
      return "Divine & Manifestations";
    default:
      return "Sacred Relation";
  }
}

export default function LineageConstellation({
  centralCharacter,
  relations,
}: LineageConstellationProps) {
  const [activeFilter, setActiveFilter] = useState<FilterCategory>("all");
  const [selectedId, setSelectedId] = useState<string | null>(relations[0]?.id ?? null);

  const availableCategories = useMemo(() => {
    const set = new Set(relations.map((r) => r.kind).filter(Boolean));
    return CATEGORIES.filter((c) => c.key === "all" || set.has(c.key as any));
  }, [relations]);

  const filteredRelations = useMemo(() => {
    if (activeFilter === "all") return relations;
    return relations.filter((r) => r.kind === activeFilter);
  }, [relations, activeFilter]);

  const selectedRelation = useMemo(() => {
    if (!selectedId) return filteredRelations[0] ?? null;
    return relations.find((r) => r.id === selectedId) ?? filteredRelations[0] ?? null;
  }, [relations, selectedId, filteredRelations]);

  // Geometry calculations for SVG radial orbit
  const viewBoxSize = 360;
  const center = viewBoxSize / 2;
  const radius = 122;

  const nodePositions = useMemo(() => {
    const count = filteredRelations.length;
    if (count === 0) return [];
    return filteredRelations.map((rel, index) => {
      const angle = (2 * Math.PI * index) / count - Math.PI / 2;
      const x = center + radius * Math.cos(angle);
      const y = center + radius * Math.sin(angle);
      return { rel, x, y, angle };
    });
  }, [filteredRelations, center, radius]);

  if (relations.length === 0) {
    return null;
  }

  return (
    <div className="constellation-container">
      {/* Category filter pills */}
      {availableCategories.length > 2 && (
        <div className="constellation-pills" role="tablist" aria-label="Relation categories">
          {availableCategories.map((cat) => {
            const count =
              cat.key === "all"
                ? relations.length
                : relations.filter((r) => r.kind === cat.key).length;
            const isSelected = activeFilter === cat.key;
            return (
              <button
                key={cat.key}
                type="button"
                role="tab"
                aria-selected={isSelected}
                className={`constellation-pill ${isSelected ? "constellation-pill--active" : ""}`}
                onClick={() => {
                  setActiveFilter(cat.key);
                  const firstInCat =
                    cat.key === "all"
                      ? relations[0]?.id
                      : relations.find((r) => r.kind === cat.key)?.id;
                  if (firstInCat) setSelectedId(firstInCat);
                }}
              >
                <span>{cat.label}</span>
                <span className="constellation-pill-badge">{count}</span>
              </button>
            );
          })}
        </div>
      )}

      {/* SVG Constellation Canvas */}
      <div className="constellation-canvas-wrap">
        <svg
          viewBox={`0 0 ${viewBoxSize} ${viewBoxSize}`}
          className="constellation-svg"
          aria-label={`Constellation map centered on ${centralCharacter.name}`}
        >
          {/* Orbital rings */}
          <circle
            cx={center}
            cy={center}
            r={radius}
            fill="none"
            stroke="var(--hairline-subtle)"
            strokeWidth="1"
            strokeDasharray="3 4"
          />
          <circle
            cx={center}
            cy={center}
            r={radius * 0.55}
            fill="none"
            stroke="var(--hairline-subtle)"
            strokeWidth="0.8"
            strokeDasharray="2 3"
          />

          {/* Connection lines to orbital nodes */}
          {nodePositions.map(({ rel, x, y }) => {
            const isSelected = selectedRelation?.id === rel.id;
            return (
              <line
                key={`line-${rel.id}`}
                x1={center}
                y1={center}
                x2={x}
                y2={y}
                stroke={isSelected ? categoryColor(rel.kind) : "var(--hairline)"}
                strokeWidth={isSelected ? 1.75 : 1}
                strokeOpacity={isSelected ? 0.9 : 0.4}
                className="constellation-line"
              />
            );
          })}

          {/* Center node: Illuminated Diya core */}
          <g className="constellation-center-node">
            <circle
              cx={center}
              cy={center}
              r="26"
              fill="var(--paper-raised)"
              stroke="var(--saffron)"
              strokeWidth="1.5"
            />
            <circle
              cx={center}
              cy={center}
              r="8"
              fill="var(--saffron)"
              className="constellation-flame"
            />
            <text
              x={center}
              y={center + 38}
              textAnchor="middle"
              className="constellation-center-label"
            >
              {centralCharacter.name}
            </text>
          </g>

          {/* Orbital nodes */}
          {nodePositions.map(({ rel, x, y }) => {
            const isSelected = selectedRelation?.id === rel.id;
            const nodeColor = categoryColor(rel.kind);
            return (
              <g
                key={`node-${rel.id}`}
                className={`constellation-node ${isSelected ? "constellation-node--selected" : ""}`}
                onClick={() => setSelectedId(rel.id)}
                role="button"
                tabIndex={0}
                aria-label={`${rel.name}: ${rel.as ?? "related"}`}
                onKeyDown={(e) => {
                  if (e.key === "Enter" || e.key === " ") {
                    e.preventDefault();
                    setSelectedId(rel.id);
                  }
                }}
              >
                {/* Selection outer pulse ring */}
                {isSelected && (
                  <circle
                    cx={x}
                    cy={y}
                    r="20"
                    fill="none"
                    stroke={nodeColor}
                    strokeWidth="1.5"
                    strokeOpacity="0.4"
                    className="constellation-pulse-ring"
                  />
                )}
                {/* Background disc */}
                <circle
                  cx={x}
                  cy={y}
                  r="14"
                  fill="var(--paper-raised)"
                  stroke={isSelected ? nodeColor : "var(--hairline)"}
                  strokeWidth={isSelected ? 2 : 1}
                />
                {/* Colored inner dot */}
                <circle cx={x} cy={y} r="5" fill={nodeColor} />
                {/* Label text */}
                <text
                  x={x}
                  y={y + (y > center ? 22 : -18)}
                  textAnchor="middle"
                  className={`constellation-node-label ${isSelected ? "constellation-node-label--selected" : ""}`}
                >
                  {rel.name}
                </text>
              </g>
            );
          })}
        </svg>
      </div>

      {/* Selected Relation Preview Card */}
      {selectedRelation && (
        <div className="constellation-card enter">
          <div className="constellation-card-header">
            <div className="constellation-card-meta">
              <span className="constellation-card-kind">
                {categoryTitle(selectedRelation.kind)}
              </span>
              <h3 className="constellation-card-name">{selectedRelation.name}</h3>
              {selectedRelation.as && (
                <p className="constellation-card-as">{selectedRelation.as}</p>
              )}
            </div>
            <Link
              to={`/character/${selectedRelation.id}`}
              className="constellation-card-link"
              viewTransition
            >
              <span>Explore</span>
              <span aria-hidden="true">→</span>
            </Link>
          </div>
          {selectedRelation.bio && (
            <p className="constellation-card-bio">{selectedRelation.bio}</p>
          )}
        </div>
      )}
    </div>
  );
}
