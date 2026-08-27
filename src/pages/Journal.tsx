import { useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { api } from "../api";
import { markStoryTransition } from "../storyTransition";
import type { DharmicReflection } from "../types";

export default function Journal() {
  const [reflections, setReflections] = useState<DharmicReflection[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);
  const [selectedEpic, setSelectedEpic] = useState<string>("all");

  useEffect(() => {
    api
      .reflections()
      .then((data) => {
        setReflections(data);
        setLoading(false);
      })
      .catch(() => {
        setError(true);
        setLoading(false);
      });
  }, []);

  const availableEpics = useMemo(() => {
    const set = new Set(
      reflections
        .map((r) => r.epic)
        .filter((e): e is string => Boolean(e))
    );
    return ["all", ...Array.from(set)];
  }, [reflections]);

  const filteredReflections = useMemo(() => {
    if (selectedEpic === "all") return reflections;
    return reflections.filter((r) => r.epic === selectedEpic);
  }, [reflections, selectedEpic]);

  const handleDelete = async (chapterId: string) => {
    if (!window.confirm("Remove this reflection from your journal?")) return;
    try {
      await api.deleteReflection(chapterId);
      setReflections((list) => list.filter((r) => r.chapterId !== chapterId));
    } catch {
      // Ignore
    }
  };

  const handleExport = () => {
    if (reflections.length === 0) return;
    const lines = [
      "# Enlightend — My Dharmic Reflections",
      `Exported on ${new Date().toLocaleDateString(undefined, { dateStyle: "long" })}`,
      "",
      "---",
      "",
    ];

    for (const r of reflections) {
      lines.push(`## ${r.storyTitle ?? "Story"} — Chapter ${r.chapterSequence ?? ""}: ${r.chapterTitle ?? ""}`);
      lines.push(`*Collection: ${r.epic ?? ""} · Date: ${new Date(r.updatedAt).toLocaleDateString()}*`);
      lines.push("");
      lines.push(`> ${r.prompt}`);
      lines.push("");
      lines.push(r.body);
      lines.push("");
      lines.push("---");
      lines.push("");
    }

    const blob = new Blob([lines.join("\n")], { type: "text/markdown;charset=utf-8" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `dharmic-reflections-${new Date().toISOString().slice(0, 10)}.md`;
    a.click();
    URL.revokeObjectURL(url);
  };

  if (loading) {
    return (
      <div className="page" role="status" aria-busy="true">
        <span className="sr-only">Loading your journal…</span>
        <div aria-hidden="true">
          <div className="skel skel-line" style={{ width: "9rem", height: "0.8rem" }} />
          <div
            className="skel skel-line"
            style={{ width: "50%", height: "1.8rem", marginTop: "1.4rem" }}
          />
          <div
            className="skel skel-block"
            style={{ height: "6rem", marginTop: "1.4rem" }}
          />
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="page status status--error enter">
        Unable to load journal entries.
      </div>
    );
  }

  return (
    <div className="page journal-page">
      <header className="journal-header enter">
        <div className="journal-header-top">
          <div>
            <h1 className="app-title">Dharmic Journal</h1>
            <p className="app-subtitle">
              Personal realizations, insights, and prayers recorded across your sacred reading.
            </p>
          </div>
          {reflections.length > 0 && (
            <button
              type="button"
              className="journal-export-btn"
              onClick={handleExport}
              title="Download your reflections as Markdown"
            >
              Export Journal
            </button>
          )}
        </div>

        {/* Epic Filter Tabs */}
        {availableEpics.length > 2 && (
          <div className="journal-filters" role="tablist">
            {availableEpics.map((epic) => (
              <button
                key={epic}
                type="button"
                role="tab"
                aria-selected={selectedEpic === epic}
                className={`journal-filter-pill ${selectedEpic === epic ? "journal-filter-pill--active" : ""}`}
                onClick={() => setSelectedEpic(epic)}
              >
                {epic === "all" ? "All Collections" : epic}
              </button>
            ))}
          </div>
        )}
      </header>

      {filteredReflections.length === 0 ? (
        <div className="journal-empty enter">
          <p className="journal-empty-prompt">
            {reflections.length === 0
              ? "You haven't recorded any reflections yet. While reading any chapter, open the reflection drawer below the significance section to record your thoughts."
              : "No reflections found in this collection."}
          </p>
          <Link to="/" className="button-primary" style={{ display: "inline-block", marginTop: "1rem" }} viewTransition>
            Browse the Library →
          </Link>
        </div>
      ) : (
        <div className="journal-list enter-stagger">
          {filteredReflections.map((r) => (
            <article key={r.id} className="journal-card">
              <header className="journal-card-header">
                <div className="journal-card-meta">
                  <span className="journal-card-epic">{r.epic}</span>
                  <h2 className="journal-card-title">
                    {r.storyTitle} · <span className="journal-card-ch">Ch. {r.chapterSequence}: {r.chapterTitle}</span>
                  </h2>
                </div>
                <span className="journal-card-date">
                  {new Date(r.updatedAt).toLocaleDateString(undefined, {
                    month: "short",
                    day: "numeric",
                    year: "numeric",
                  })}
                </span>
              </header>

              <blockquote className="journal-card-prompt">
                "{r.prompt}"
              </blockquote>

              <p className="journal-card-body">{r.body}</p>

              <footer className="journal-card-footer">
                <Link
                  to={`/story/${r.storyId}/chapter/${r.chapterId}`}
                  className="journal-card-link"
                  viewTransition
                  onClick={markStoryTransition}
                >
                  Read chapter again →
                </Link>
                <button
                  type="button"
                  className="journal-card-delete"
                  onClick={() => handleDelete(r.chapterId)}
                  aria-label="Delete reflection"
                >
                  Delete
                </button>
              </footer>
            </article>
          ))}
        </div>
      )}
    </div>
  );
}
