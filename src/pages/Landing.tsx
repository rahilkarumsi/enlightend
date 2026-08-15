import { Link } from "react-router-dom";
import PublicHeader from "../components/PublicHeader";
import Reveal from "../components/Reveal";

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
          <h1>
            What happened,
            <br />
            and why it <em>matters</em>.
          </h1>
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
          <div className="bezel bezel--accent landing-hero-bezel">
            <div className="bezel-core landing-hero-bezel-core">
              <img
                src="/images/diya-hero.jpg"
                alt="Lit oil lamps glowing against the dark, on stone steps"
                className="landing-hero-photo"
              />
            </div>
          </div>
          <p className="landing-photo-credit">
            Photo by{" "}
            <a href="https://unsplash.com/@dilipr_13" target="_blank" rel="noopener noreferrer">
              Dilip Rathod
            </a>
          </p>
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
        <div
          className="landing-photo-band"
          style={{ backgroundImage: "url(/images/temple-band.jpg)" }}
        >
          <div className="landing-photo-band-scrim">
            <h2>Begin with a single chapter.</h2>
            <Link
              to="/signup"
              className="button-primary landing-cta landing-cta--on-dark"
              viewTransition
            >
              Create an account
              <span className="landing-cta-icon" aria-hidden="true">↗</span>
            </Link>
          </div>
        </div>
        <p className="landing-photo-credit landing-photo-credit--band">
          Temple pillars at Lepakshi. Photo by{" "}
          <a href="https://unsplash.com/@suhashanjar" target="_blank" rel="noopener noreferrer">
            Suhas Hanjar
          </a>
        </p>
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
