import { NavLink, Outlet } from "react-router-dom";
import { useAuth } from "./auth";

function App() {
  const { user } = useAuth();

  return (
    <>
      <nav className="app-nav">
        <span className="app-nav-spacer" aria-hidden="true" />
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
    </>
  );
}

export default App;
