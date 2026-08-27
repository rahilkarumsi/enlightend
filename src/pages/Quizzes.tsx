import { useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { api } from "../api";
import type { QuizSummary } from "../types";

// Groups the flat, already-ordered quiz list into epics for display,
// preserving the API's order without re-sorting — same pattern as Home.
function groupByEpic(quizzes: QuizSummary[]) {
  const groups: { epic: string; quizzes: QuizSummary[] }[] = [];
  for (const quiz of quizzes) {
    const last = groups.at(-1);
    if (last && last.epic === quiz.epic) last.quizzes.push(quiz);
    else groups.push({ epic: quiz.epic, quizzes: [quiz] });
  }
  return groups;
}

export default function Quizzes() {
  const [quizzes, setQuizzes] = useState<QuizSummary[] | null>(null);
  const [error, setError] = useState(false);

  useEffect(() => {
    api.quizzes().then(setQuizzes).catch(() => setError(true));
  }, []);

  const groups = useMemo(() => (quizzes ? groupByEpic(quizzes) : []), [quizzes]);

  if (error)
    return (
      <div className="page status status--error enter">
        Could not reach the quizzes.
      </div>
    );
  if (!quizzes)
    return (
      <div className="page" role="status" aria-busy="true">
        <span className="sr-only">Loading the quizzes…</span>
        <header className="home-header" aria-hidden="true">
          <div className="skel skel-title" />
          <div
            className="skel skel-line"
            style={{ width: "70%", margin: "0.7rem auto 0" }}
          />
        </header>
        <div className="story-list" style={{ marginTop: "0.5rem" }} aria-hidden="true">
          {Array.from({ length: 4 }).map((_, i) => (
            <div key={i} className="skel skel-block" style={{ height: "5.4rem" }} />
          ))}
        </div>
      </div>
    );

  return (
    <div className="page">
      <header className="home-header enter">
        <h1 className="app-title">Quizzes</h1>
        <p className="app-subtitle">
          A quiet way to check what stayed with you. One quiz for every
          story that's been written in full.
        </p>
      </header>

      {quizzes.length === 0 && (
        <p className="planned-notice" style={{ marginTop: "1.5rem" }}>
          No quizzes yet. They will appear here as stories are written.
        </p>
      )}

      {groups.map((group) => (
        <section key={group.epic} className="epic-group">
          <h2 className="epic-group-title">{group.epic}</h2>
          <ol className="story-list enter-stagger">
            {group.quizzes.map((quiz) => (
              <li key={quiz.storyId}>
                <Link
                  className="story-card"
                  to={`/quizzes/${quiz.storyId}`}
                  viewTransition
                >
                  <div className="story-card-main">
                    <div className="story-card-epic">{quiz.section}</div>
                    <h2 className="story-card-title">{quiz.title}</h2>
                    <p className="quiz-card-meta">
                      {quiz.questionCount} question{quiz.questionCount === 1 ? "" : "s"}
                      {quiz.bestScore !== null && (
                        <>
                          {" "}
                          · Best: {quiz.bestScore} of {quiz.bestTotal}
                        </>
                      )}
                    </p>
                  </div>
                </Link>
              </li>
            ))}
          </ol>
        </section>
      ))}

      <footer className="home-footer">
        <p>
          These questions are a first draft awaiting review alongside their
          stories. They check comprehension, not memorization. Retake any
          quiz as often as you like.
        </p>
      </footer>
    </div>
  );
}
