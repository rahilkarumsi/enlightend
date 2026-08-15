import { Link } from "react-router-dom";
import PublicHeader from "../components/PublicHeader";

function LampMark() {
  return (
    <svg
      className="landing-lamp"
      viewBox="0 0 240 240"
      fill="none"
      role="img"
      aria-label="An oil lamp, illustrated"
    >
      <circle cx="120" cy="108" r="60" className="landing-lamp-ring" />
      <circle cx="120" cy="108" r="86" className="landing-lamp-ring" />
      <circle cx="120" cy="108" r="112" className="landing-lamp-ring" />
      <path
        d="M120 62c-19 26-21 46 0 60 21-14 19-34 0-60Z"
        className="landing-lamp-flame"
      />
      <path
        d="M40 148c0 22 36 34 80 34s80-12 80-34"
        className="landing-lamp-bowl"
      />
      <path
        d="M40 148c0-9 36-16 80-16s80 7 80 16"
        className="landing-lamp-bowl"
      />
    </svg>
  );
}

export default function Landing() {
  return (
    <div className="landing">
      <PublicHeader />

      <section className="landing-hero">
        <div className="landing-hero-copy enter">
          <h1>What happened, and why it matters.</h1>
          <p className="landing-hero-sub">
            Chapter-by-chapter retellings of the Ramayana, Mahabharata, and
            more, each paired with the dharma behind it.
          </p>
          <div className="landing-hero-ctas">
            <Link to="/signup" className="button-primary" viewTransition>
              Create an account
            </Link>
            <Link to="/login" className="button-secondary" viewTransition>
              Sign in
            </Link>
          </div>
        </div>
        <div className="landing-hero-asset" aria-hidden="true">
          <LampMark />
        </div>
      </section>

      <section className="landing-section">
        <p className="landing-prose">
          The catalog spans 152 stories across six collections: the Ramayana
          and Mahabharata, Krishna and the Bhagavata Purana, Shiva, the Devi,
          and the sages and devotees around them. Twelve are written in full
          today. The rest are catalogued and waiting, shown honestly as
          coming soon rather than hidden, so the shape of the whole tradition
          stays visible while it's being written.
        </p>
      </section>

      <section className="landing-section landing-demo">
        <aside className="significance">
          <h2 className="significance-heading">Significance</h2>
          <p className="significance-body">
            It is precisely at the shore of what we believe possible that
            the deeper question is asked: not how far can you leap, but do
            you know who you are?
          </p>
        </aside>
        <div className="landing-demo-copy">
          <h2>Every chapter, twice.</h2>
          <p>
            Once as narrative, once as meaning. The passage on the left is
            from the opening of Hanuman's Leap to Lanka, exactly as it reads
            in the app. Other retellings give you what happened. This one
            also tells you why it's still worth reading.
          </p>
        </div>
      </section>

      <section className="landing-section landing-steps">
        <div className="landing-step">
          <h3>Choose a story from the library.</h3>
          <p>Grouped by collection, in the order the tradition tells them.</p>
        </div>
        <div className="landing-step">
          <h3>Read at your own pace.</h3>
          <p>Short chapters, a recap when you return, nothing to catch up on.</p>
        </div>
        <div className="landing-step">
          <h3>Watch your path take shape.</h3>
          <p>My Journey tracks what you've read across the whole catalog.</p>
        </div>
      </section>

      <footer className="landing-footer">
        <p>
          Every retelling here is a first draft awaiting human review for
          accuracy and faithfulness.
        </p>
        <p className="landing-footer-links">
          <Link to="/signup" viewTransition>Create an account</Link>
          <span aria-hidden="true">·</span>
          <Link to="/login" viewTransition>Sign in</Link>
        </p>
      </footer>
    </div>
  );
}
