import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { api } from "../api";
import { markStoryTransition } from "../storyTransition";
import type { SadhanaPath } from "../types";

export default function Sadhana() {
  const [paths, setPaths] = useState<SadhanaPath[]>([]);
  const [activePathId, setActivePathId] = useState<string>("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);

  useEffect(() => {
    api
      .sadhanaPaths()
      .then((data) => {
        setPaths(data);
        if (data.length > 0) {
          setActivePathId(data[0].id);
        }
        setLoading(false);
      })
      .catch(() => {
        setError(true);
        setLoading(false);
      });
  }, []);

  const activePath = paths.find((p) => p.id === activePathId) || paths[0];

  if (loading) {
    return (
      <div className="page" role="status" aria-busy="true">
        <span className="sr-only">Loading sadhana paths…</span>
        <div aria-hidden="true">
          <div className="skel skel-line" style={{ width: "10rem", height: "0.8rem" }} />
          <div
            className="skel skel-line"
            style={{ width: "60%", height: "1.8rem", marginTop: "1.4rem" }}
          />
          <div
            className="skel skel-block"
            style={{ height: "12rem", marginTop: "1.4rem" }}
          />
        </div>
      </div>
    );
  }

  if (error || !activePath) {
    return (
      <div className="page status status--error enter">
        Unable to load sadhana reading paths.
      </div>
    );
  }

  return (
    <div className="page sadhana-page">
      <header className="sadhana-header enter">
        <div className="sadhana-header-badge">
          <span className="sadhana-header-flame" aria-hidden="true">🪔</span>
          <span>GUIDED CONTEMPLATIVE PATHS</span>
        </div>
        <h1 className="app-title">Thematic Sadhana</h1>
        <p className="app-subtitle">
          Curated 7-day reading journeys connecting sacred stories across epics into cohesive daily contemplations.
        </p>
      </header>

      {/* Path Selector Tabs */}
      <div className="sadhana-path-selector enter-stagger">
        {paths.map((p) => {
          const isSelected = p.id === activePathId;
          const percent = Math.round((p.completedDays / p.durationDays) * 100);
          return (
            <button
              key={p.id}
              type="button"
              className={`sadhana-selector-card ${
                isSelected ? "sadhana-selector-card--active" : ""
              }`}
              onClick={() => setActivePathId(p.id)}
            >
              <div className="sadhana-selector-top">
                <span className="sadhana-selector-icon" aria-hidden="true">
                  {p.mandalaSymbol}
                </span>
                <span className="sadhana-selector-theme">{p.theme}</span>
              </div>
              <h2 className="sadhana-selector-title">{p.title}</h2>
              <div className="sadhana-selector-progress-row">
                <div className="sadhana-selector-track">
                  <div
                    className="sadhana-selector-fill"
                    style={{ width: `${percent}%` }}
                  />
                </div>
                <span className="sadhana-selector-count">
                  {p.isCompleted ? "Completed" : `${p.completedDays} of ${p.durationDays} days`}
                </span>
              </div>
            </button>
          );
        })}
      </div>

      {/* Active Path Showcase */}
      <section className="sadhana-active-card enter" aria-label={activePath.title}>
        <div className="sadhana-active-meta">
          <span className="sadhana-active-theme">{activePath.theme}</span>
          <span className="sadhana-active-duration">7-Day Journey</span>
        </div>

        <h2 className="sadhana-active-title">{activePath.title}</h2>
        <p className="sadhana-active-desc">{activePath.description}</p>

        {/* 7-Petal Mandala Indicator */}
        <div className="sadhana-mandala-container">
          <div className="sadhana-mandala-nodes">
            {activePath.days.map((day) => {
              const isCurrent = !activePath.isCompleted && day.day === activePath.currentDay;
              const isPast = Boolean(day.isCompleted);
              return (
                <div
                  key={day.day}
                  className={`sadhana-mandala-node ${
                    isPast
                      ? "sadhana-mandala-node--completed"
                      : isCurrent
                      ? "sadhana-mandala-node--current"
                      : ""
                  }`}
                  title={`Day ${day.day}: ${day.title}`}
                >
                  <span className="sadhana-mandala-num">
                    {isPast ? "✓" : day.day}
                  </span>
                  <span className="sadhana-mandala-sub">Day {day.day}</span>
                </div>
              );
            })}
          </div>
        </div>

        {/* Active Day Highlight */}
        {!activePath.isCompleted && (
          <div className="sadhana-next-banner">
            <div>
              <span className="sadhana-next-kicker">Recommended for Today · Day {activePath.currentDay}</span>
              <h3 className="sadhana-next-title">
                {activePath.days[activePath.currentDay - 1]?.title}
              </h3>
              <p className="sadhana-next-sub">
                {activePath.days[activePath.currentDay - 1]?.storyTitle} ({activePath.days[activePath.currentDay - 1]?.epic})
              </p>
            </div>
            <Link
              to={`/story/${activePath.days[activePath.currentDay - 1]?.storyId}/chapter/${activePath.days[activePath.currentDay - 1]?.chapterId}`}
              className="button-primary sadhana-next-btn"
              viewTransition
              onClick={markStoryTransition}
            >
              Begin Day {activePath.currentDay} →
            </Link>
          </div>
        )}

        {/* Day-by-Day Detailed Schedule */}
        <div className="sadhana-days-list">
          <h3 className="sadhana-schedule-heading">The 7 Contemplations</h3>
          {activePath.days.map((day) => (
            <article
              key={day.day}
              className={`sadhana-day-item ${
                day.isCompleted ? "sadhana-day-item--completed" : ""
              }`}
            >
              <div className="sadhana-day-left">
                <span className="sadhana-day-badge">
                  {day.isCompleted ? "✓ Day " + day.day : `Day ${day.day}`}
                </span>
                <span className="sadhana-day-epic">{day.epic}</span>
              </div>

              <div className="sadhana-day-center">
                <h4 className="sadhana-day-title">{day.title}</h4>
                <p className="sadhana-day-story">
                  From: <em>{day.storyTitle}</em>
                </p>
                <div className="sadhana-day-focus">
                  <span className="sadhana-day-focus-label">Contemplation:</span>
                  <p className="sadhana-day-focus-text">"{day.contemplationFocus}"</p>
                </div>
              </div>

              <div className="sadhana-day-right">
                <Link
                  to={`/story/${day.storyId}/chapter/${day.chapterId}`}
                  className="sadhana-day-read-btn"
                  viewTransition
                  onClick={markStoryTransition}
                >
                  {day.isCompleted ? "Re-read" : "Read →"}
                </Link>
              </div>
            </article>
          ))}
        </div>
      </section>
    </div>
  );
}
