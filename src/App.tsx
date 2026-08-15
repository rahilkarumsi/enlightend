import { NavLink, Outlet } from "react-router-dom";
import { useAuth } from "./auth";
import ChatWidget from "./components/ChatWidget";
import BrandMark from "./components/BrandMark";
import AppTour from "./components/AppTour";
import { hasCompletedTour } from "./components/tourUtils";
import { useEffect, useState } from "react";

function App() {
  const { user } = useAuth();
  const [showTour, setShowTour] = useState(false);

  useEffect(() => {
    if (user && !hasCompletedTour()) {
      // Small delay so the app UI settles first
      const timer = setTimeout(() => setShowTour(true), 600);
      return () => clearTimeout(timer);
    }
  }, [user]);

  const handleTourComplete = () => setShowTour(false);

  return (
    <>
      <nav className="app-nav">
        <NavLink to="/" end viewTransition className="app-nav-brand" aria-label="enlightend, Library">
          <span className="app-nav-brand-badge" aria-hidden="true">
            <BrandMark size={16} />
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
        </span>
        <NavLink to="/profile" viewTransition className="app-nav-account" aria-label="Profile">
          <span className="app-nav-account-avatar" aria-hidden="true">
            {user?.avatar}
          </span>
        </NavLink>
      </nav>
      <Outlet />
      <ChatWidget />
      {showTour && <AppTour onComplete={handleTourComplete} />}
    </>
  );
}

export default App;
