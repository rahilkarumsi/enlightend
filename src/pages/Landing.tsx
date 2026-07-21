import { Link } from "react-router-dom";
import PublicHeader from "../components/PublicHeader";
import Reveal from "../components/Reveal";

function LampMark() {
  return (
    <svg
      className="landing-lamp"
      viewBox="0 0 240 240"
      fill="none"
      role="img"
      aria-label="An oil lamp, illustrated"
    >
      <circle cx="120" cy="112" r="52" className="landing-lamp-ring" />
      <circle cx="120" cy="112" r="76" className="landing-lamp-ring" />
      <circle cx="120" cy="112" r="100" className="landing-lamp-ring" />
      <circle cx="120" cy="112" r="118" className="landing-lamp-ring landing-lamp-ring--faint" />
      <path
        d="M120 64c-20 27-22 48 0 62 22-14 20-35 0-62Z"
        className="landing-lamp-flame"
      />
      <path
        d="M36 150c0 23 38 36 84 36s84-13 84-36"
        className="landing-lamp-bowl"
      />
      <path
        d="M36 150c0-10 38-17 84-17s84 7 84 17"
        className="landing-lamp-bowl"
      />
      <path d="M92 150c0-8 12-14 28-14s28 6 28 14" className="landing-lamp-bowl-inner" />
    </svg>
  );
}

const COLLECTIONS = [
  {
    name: "Ramayana",
    count: 19,
    note: "Ram's exile, the war for Sita, and the return to Ayodhya. The only collection written so far.",
    featured: true,
  },
  {
    name: "Mahabharata",
    count: 47,
    note: "The Pandavas, the Kauravas, and the war that ends an age.",
  },
  {
    name: "Krishna",
    count: 31,
    note: "From Vrindavan to the Bhagavad Gita.",
  },
  {
    name: "Shiva",
    count: 17,
    note: "The ascetic, the destroyer, the household god.",
  },
  {
    name: "Devi",
    count: 13,
    note: "The goddess in her many forms, from Durga to Kali.",
  },
  {
    name: "Sages & Devotees",
    count: 25,
    note: "The rishis and devotees who carry the tradition forward.",
  },
];

export default function Landing() {
  return (
    <div className="landing">
      <PublicHeader />

      <section className="landing-hero">
        <Reveal className="landing-hero-copy">
          <span className="landing-eyebrow">Itihasa &amp; Purana</span>
          <h1>What happened, and why it matters.</h1>
          <p className="landing-hero-sub">
            Chapter-by-chapter retellings of the Ramayana, Mahabharata, and
            more, each paired with the dharma behind it.
          </p>
          <div className="landing-hero-ctas">
            <Link to="/signup" className="button-primary landing-cta" viewTransition>
              Create an account
              <span className="landing-cta-icon" aria-hidden="true">↗</span>
            </Link>
            <Link to="/login" className="button-secondary" viewTransition>
              Sign in
            </Link>
          </div>
        </Reveal>
        <Reveal className="landing-hero-asset" delay={120}>
          <div className="bezel bezel--accent landing-hero-bezel" aria-hidden="true">
            <div className="bezel-core landing-hero-bezel-core">
              <LampMark />
            </div>
          </div>
        </Reveal>
      </section>

      <Reveal className="landing-section">
        <p className="landing-prose">
          The catalog spans <strong>152 stories</strong> across six
          collections. <strong>Twelve are written in full today</strong>, all
          in the Ramayana. The rest are catalogued and waiting, shown
          honestly as coming soon rather than hidden, so the shape of the
          whole tradition stays visible while it's being written.
        </p>
      </Reveal>

      <Reveal className="landing-section landing-collections-section">
        <h2 className="landing-section-title">Six collections, one library.</h2>
        <div className="landing-bento">
          {COLLECTIONS.map((c) => (
            <div
              key={c.name}
              className={"bezel landing-collection" + (c.featured ? " bezel--accent" : "")}
            >
              <div className="bezel-core landing-collection-core">
                <div className="landing-collection-top">
                  <h3>{c.name}</h3>
                  <span className="landing-collection-count">{c.count}</span>
                </div>
                <p>{c.note}</p>
              </div>
            </div>
          ))}
        </div>
      </Reveal>

      <Reveal className="landing-section landing-demo">
        <div className="bezel landing-demo-bezel">
          <div className="bezel-core landing-demo-core">
            <aside className="significance">
              <h2 className="significance-heading">Significance</h2>
              <p className="significance-body">
                It is precisely at the shore of what we believe possible
                that the deeper question is asked: not how far can you
                leap, but do you know who you are?
              </p>
            </aside>
          </div>
        </div>
        <div className="landing-demo-copy">
          <h2>Every chapter, twice.</h2>
          <p>
            Once as narrative, once as meaning. The passage on the left is
            from the opening of Hanuman's Leap to Lanka, exactly as it reads
            in the app. Other retellings give you what happened. This one
            also tells you why it's still worth reading.
          </p>
        </div>
      </Reveal>

      <Reveal className="landing-section landing-steps">
        <div className="landing-step bezel">
          <div className="bezel-core landing-step-core">
            <span className="landing-step-seq">1</span>
            <h3>Choose a story from the library.</h3>
            <p>Grouped by collection, in the order the tradition tells them.</p>
          </div>
        </div>
        <div className="landing-step bezel">
          <div className="bezel-core landing-step-core">
            <span className="landing-step-seq">2</span>
            <h3>Read at your own pace.</h3>
            <p>Short chapters, a recap when you return, nothing to catch up on.</p>
          </div>
        </div>
        <div className="landing-step bezel">
          <div className="bezel-core landing-step-core">
            <span className="landing-step-seq">3</span>
            <h3>Watch your path take shape.</h3>
            <p>My Journey tracks what you've read across the whole catalog.</p>
          </div>
        </div>
      </Reveal>

      <Reveal className="landing-cta-band">
        <div className="bezel bezel--accent landing-cta-bezel">
          <div className="bezel-core landing-cta-core">
            <h2>Begin with a single chapter.</h2>
            <Link to="/signup" className="button-primary landing-cta" viewTransition>
              Create an account
              <span className="landing-cta-icon" aria-hidden="true">↗</span>
            </Link>
          </div>
        </div>
      </Reveal>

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
