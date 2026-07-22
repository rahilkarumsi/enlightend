import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { api } from "../api";
import type { QuizDetail } from "../types";

type Phase = "intro" | "question" | "results";

function reflection(score: number, total: number): string {
  const ratio = total > 0 ? score / total : 0;
  if (ratio === 1) return "You have carried every part of this story with you.";
  if (ratio >= 0.6) return "You know this story well — a detail or two is worth another look.";
  return "Worth reading again. The story has more to give.";
}

export default function Quiz() {
  const { storyId } = useParams();
  const [quiz, setQuiz] = useState<QuizDetail | null>(null);
  const [error, setError] = useState(false);

  const [phase, setPhase] = useState<Phase>("intro");
  const [index, setIndex] = useState(0);
  const [answers, setAnswers] = useState<Record<string, number>>({});
  const [checked, setChecked] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [finalScore, setFinalScore] = useState<number | null>(null);

  useEffect(() => {
    if (!storyId) return;
    setQuiz(null);
    setPhase("intro");
    setFinalScore(null);
    api.quiz(storyId).then(setQuiz).catch(() => setError(true));
    window.scrollTo(0, 0);
  }, [storyId]);

  if (error)
    return (
      <div className="page status status--error enter">Quiz not found.</div>
    );
  if (!quiz)
    return (
      <div className="page reader" role="status" aria-busy="true">
        <span className="sr-only">Loading the quiz…</span>
        <div aria-hidden="true">
          <div className="skel skel-line" style={{ width: "9rem", height: "0.8rem" }} />
          <div
            className="skel skel-line"
            style={{ width: "60%", height: "1.6rem", marginTop: "1.4rem" }}
          />
          <div
            className="skel skel-block"
            style={{ height: "2.6rem", width: "10rem", marginTop: "1.4rem" }}
          />
        </div>
      </div>
    );

  const begin = () => {
    setAnswers({});
    setIndex(0);
    setChecked(false);
    setFinalScore(null);
    setPhase("question");
    window.scrollTo(0, 0);
  };

  const question = quiz.questions[index];
  const selected = answers[question?.id];
  const isLast = index === quiz.questions.length - 1;

  const selectChoice = (choiceIndex: number) => {
    if (checked) return;
    setAnswers((a) => ({ ...a, [question.id]: choiceIndex }));
  };

  const advance = async () => {
    if (!checked) {
      setChecked(true);
      return;
    }
    if (!isLast) {
      setIndex((i) => i + 1);
      setChecked(false);
      window.scrollTo(0, 0);
      return;
    }
    setSubmitting(true);
    try {
      const payload = quiz.questions.map((q) => ({
        questionId: q.id,
        choiceIndex: answers[q.id] ?? -1,
      }));
      const res = await api.submitQuiz(quiz.storyId, payload);
      setFinalScore(res.score);
      setPhase("results");
      window.scrollTo(0, 0);
    } catch {
      setError(true);
    } finally {
      setSubmitting(false);
    }
  };

  if (phase === "intro") {
    return (
      <div className="page">
        <nav className="breadcrumb">
          <Link to="/quizzes" viewTransition>
            ← Quizzes
          </Link>
        </nav>
        <header className="story-header enter">
          <div className="story-card-epic">
            {quiz.epic} · {quiz.section}
          </div>
          <h1>{quiz.title}</h1>
          <p className="source-attribution">{quiz.sourceAttribution}</p>
          <p className="story-desc">
            {quiz.questions.length} questions.{" "}
            {quiz.attemptsCount > 0
              ? `Best so far: ${quiz.bestScore} of ${quiz.bestTotal}.`
              : "You haven't taken this one yet."}
          </p>
          {quiz.reviewFlag && (
            <p className="review-flag">
              <span className="review-flag-label">A note on this story</span>{" "}
              {quiz.reviewFlag}
            </p>
          )}
          <button className="button-primary" onClick={begin}>
            {quiz.attemptsCount > 0 ? "Retake quiz" : "Begin quiz"}
          </button>
        </header>
      </div>
    );
  }

  if (phase === "question") {
    return (
      <div className="page reader">
        <nav className="breadcrumb">
          <Link to="/quizzes" viewTransition>
            ← Quizzes
          </Link>
        </nav>
        <header className="reader-header">
          <div className="reader-kicker">
            Question {index + 1} of {quiz.questions.length}
          </div>
          <h1>{question.prompt}</h1>
        </header>

        <ul className="quiz-choices" role="radiogroup" aria-label={question.prompt}>
          {question.choices.map((choice, i) => {
            const isSelected = selected === i;
            const isCorrectChoice = i === question.correctIndex;
            const revealCorrect = checked && isCorrectChoice;
            const revealWrongPick = checked && isSelected && !isCorrectChoice;
            return (
              <li key={i}>
                <button
                  type="button"
                  role="radio"
                  aria-checked={isSelected}
                  disabled={checked}
                  className={
                    "quiz-choice" +
                    (isSelected && !checked ? " quiz-choice--selected" : "") +
                    (revealCorrect ? " quiz-choice--correct" : "") +
                    (revealWrongPick ? " quiz-choice--your-answer" : "")
                  }
                  onClick={() => selectChoice(i)}
                >
                  <span className="quiz-choice-text">{choice}</span>
                  {revealCorrect && <span className="quiz-choice-tag">Correct</span>}
                  {revealWrongPick && (
                    <span className="quiz-choice-tag">Your answer</span>
                  )}
                </button>
              </li>
            );
          })}
        </ul>

        {checked && <p className="quiz-explanation">{question.explanation}</p>}

        <nav className="reader-nav">
          <span />
          <button
            className="button-primary"
            onClick={advance}
            disabled={selected === undefined || submitting}
          >
            {!checked
              ? "Check answer"
              : isLast
                ? submitting
                  ? "Scoring…"
                  : "See results"
                : "Next question →"}
          </button>
        </nav>
      </div>
    );
  }

  // Results
  if (finalScore === null) return null;
  return (
    <div className="page">
      <header className="journey-header enter">
        <h1>Quiz complete</h1>
      </header>

      <section className="quiz-score">
        <div className="quiz-score-value">
          {finalScore}
          <span className="quiz-score-fraction"> of {quiz.questions.length}</span>
        </div>
        <p className="quiz-score-reflection">
          {reflection(finalScore, quiz.questions.length)}
        </p>
      </section>

      <section>
        <h2 className="section-heading">Review</h2>
        <ol className="quiz-review-list enter-stagger">
          {quiz.questions.map((q, qi) => {
            const yourIndex = answers[q.id];
            return (
              <li key={q.id} className="quiz-review-item">
                <p className="quiz-review-prompt">
                  {qi + 1}. {q.prompt}
                </p>
                <ul className="quiz-choices">
                  {q.choices.map((choice, i) => {
                    const isCorrect = i === q.correctIndex;
                    const isYours = i === yourIndex;
                    return (
                      <li key={i}>
                        <div
                          className={
                            "quiz-choice quiz-choice--static" +
                            (isCorrect ? " quiz-choice--correct" : "") +
                            (isYours && !isCorrect ? " quiz-choice--your-answer" : "")
                          }
                        >
                          <span className="quiz-choice-text">{choice}</span>
                          {isCorrect && <span className="quiz-choice-tag">Correct</span>}
                          {isYours && !isCorrect && (
                            <span className="quiz-choice-tag">Your answer</span>
                          )}
                        </div>
                      </li>
                    );
                  })}
                </ul>
                <p className="quiz-explanation">{q.explanation}</p>
              </li>
            );
          })}
        </ol>
      </section>

      <nav className="reader-nav">
        <Link className="button-secondary" to="/quizzes" viewTransition>
          ← Quizzes
        </Link>
        <button className="button-primary" onClick={begin}>
          Retake quiz
        </button>
      </nav>
    </div>
  );
}
