import { useEffect, useState } from "react";
import { NavLink, Outlet } from "react-router-dom";
import { useAuth } from "./auth";
import { api } from "./api";
import ChatWidget from "./components/ChatWidget";
import AppTour from "./components/AppTour";
import { hasCompletedTour } from "./components/tourUtils";
import EngagementFlame from "./components/EngagementFlame";
import SearchModal from "./components/SearchModal";

function App() {
  const { user } = useAuth();
  const [showTour, setShowTour] = useState(false);
  const [showSearch, setShowSearch] = useState(false);
  const [flameIntensity, setFlameIntensity] = useState(0);

  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        setShowSearch((v) => !v);
      }
    };
    window.addEventListener("keydown", handleKeyDown);
    return () => window.removeEventListener("keydown", handleKeyDown);
  }, []);

  useEffect(() => {
    if (user && !hasCompletedTour()) {
      // Use a longer delay so the view transition from signup/login
      // has fully completed before the tour mounts. The tour overlay
      // and view transition interact badly — the transition captures
      // the overlay mid-animation and traps it.
      const timer = setTimeout(() => setShowTour(true), 800);
      return () => clearTimeout(timer);
    }
  }, [user]);

  const handleTourComplete = () => setShowTour(false);

  useEffect(() => {
    api
      .flame()
      .then((f) => setFlameIntensity(f.intensity))
      .catch(() => {});
  }, []);

  return (
    <>
      <nav className="app-nav">
        <NavLink to="/" end viewTransition className="app-nav-brand" aria-label="enlightend, Library">
          <span className="app-nav-brand-badge" aria-hidden="true">
            <EngagementFlame size={16} intensity={flameIntensity} />
          </span>
        </NavLink>
        <span className="app-nav-links">
          <NavLink to="/" end viewTransition>
            {({ isActive }) => (
              <>
                Library
                {isActive && (
                  <span
                    className="app-nav-mark"
                    style={{ viewTransitionName: "nav-indicator" }}
                  />
                )}
              </>
            )}
          </NavLink>
          <NavLink to="/journey" viewTransition>
            {({ isActive }) => (
              <>
                My Journey
                {isActive && (
                  <span
                    className="app-nav-mark"
                    style={{ viewTransitionName: "nav-indicator" }}
                  />
                )}
              </>
            )}
          </NavLink>
          <NavLink to="/quizzes" viewTransition>
            {({ isActive }) => (
              <>
                Quizzes
                {isActive && (
                  <span
                    className="app-nav-mark"
                    style={{ viewTransitionName: "nav-indicator" }}
                  />
                )}
              </>
            )}
          </NavLink>
          <NavLink to="/journal" viewTransition>
            {({ isActive }) => (
              <>
                Journal
                {isActive && (
                  <span
                    className="app-nav-mark"
                    style={{ viewTransitionName: "nav-indicator" }}
                  />
                )}
              </>
            )}
          </NavLink>
          <NavLink to="/sadhana" viewTransition>
            {({ isActive }) => (
              <>
                Sadhana
                {isActive && (
                  <span
                    className="app-nav-mark"
                    style={{ viewTransitionName: "nav-indicator" }}
                  />
                )}
              </>
            )}
          </NavLink>
        </span>
        <div className="app-nav-right">
          <button
            type="button"
            className="app-nav-search-btn"
            onClick={() => setShowSearch(true)}
            aria-label="Search catalog (⌘K)"
            title="Search catalog (⌘K)"
          >
            <span className="app-nav-search-icon" aria-hidden="true">
              🔍
            </span>
            <span className="app-nav-search-kbd">⌘K</span>
          </button>
          <NavLink to="/profile" viewTransition className="app-nav-account" aria-label="Profile">
            <span className="app-nav-account-avatar" aria-hidden="true">
              {user?.avatar}
            </span>
          </NavLink>
        </div>
      </nav>
      <Outlet />
      <ChatWidget />
      {showTour && <AppTour onComplete={handleTourComplete} />}
      <SearchModal isOpen={showSearch} onClose={() => setShowSearch(false)} />
    </>
  );
}

export default App;
