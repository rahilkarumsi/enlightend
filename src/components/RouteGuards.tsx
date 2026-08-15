import { Navigate, Outlet } from "react-router-dom";
import { useAuth } from "../auth";

function AuthGate() {
  return (
    <div className="page status" role="status" aria-busy="true">
      <span className="sr-only">Loading…</span>
    </div>
  );
}

// Wraps the reading app: signed-out visitors are sent to the landing page.
export function RequireAuth() {
  const { user, loading } = useAuth();
  if (loading) return <AuthGate />;
  if (!user) return <Navigate to="/welcome" replace />;
  return <Outlet />;
}

// Wraps landing/login/signup: already-signed-in visitors skip straight
// to the library instead of seeing a pitch for an account they have.
export function RedirectIfAuthed() {
  const { user, loading } = useAuth();
  if (loading) return <AuthGate />;
  if (user) return <Navigate to="/" replace />;
  return <Outlet />;
}
