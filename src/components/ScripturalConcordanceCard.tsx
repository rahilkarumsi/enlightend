import { Link } from "react-router-dom";
import type { ConcordanceThread } from "../concordance";
import { markStoryTransition } from "../storyTransition";

interface Props {
  thread: ConcordanceThread;
  currentStoryId?: string;
}

export default function ScripturalConcordanceCard({ thread, currentStoryId }: Props) {
  return (
    <article className="concordance-card enter" aria-label={thread.title}>
      <header className="concordance-header">
        <div className="concordance-meta">
          <span className="concordance-category">{thread.category}</span>
          <span className="concordance-sanskrit" lang="sa">{thread.sanskrit}</span>
        </div>
        <h3 className="concordance-title">{thread.title}</h3>
      </header>

      <p className="concordance-desc">{thread.description}</p>

      {/* 3-Stage Timeline */}
      <div className="concordance-timeline">
        {thread.stages.map((st, idx) => {
          const isCurrent = currentStoryId === st.storyId;
          return (
            <div
              key={idx}
              className={`concordance-stage ${isCurrent ? "concordance-stage--current" : ""}`}
            >
              <div className="concordance-stage-node">
                <span className="concordance-stage-dot" />
                {idx < thread.stages.length - 1 && <span className="concordance-stage-line" />}
              </div>

              <div className="concordance-stage-body">
                <span className="concordance-stage-label">{st.stage}</span>
                <Link
                  to={`/story/${st.storyId}`}
                  className="concordance-stage-title"
                  viewTransition
                  onClick={markStoryTransition}
                >
                  {st.storyTitle} <span className="concordance-stage-epic">({st.epic})</span>
                </Link>
                <p className="concordance-stage-summary">{st.summary}</p>
              </div>
            </div>
          );
        })}
      </div>
    </article>
  );
}
