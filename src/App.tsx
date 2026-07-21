import { NavLink, Outlet } from "react-router-dom";

function App() {
  return (
    <>
      <nav className="app-nav">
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
      </nav>
      <Outlet />
    </>
  );
}

export default App;
