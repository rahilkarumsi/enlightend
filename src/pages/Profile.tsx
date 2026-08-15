import { useEffect, useState, type FormEvent } from "react";
import { useNavigate } from "react-router-dom";
import { useAuth, ApiError } from "../auth";
import { api } from "../api";
import type { Journey } from "../types";
import { resetTour } from "../components/tourUtils";

const AVATARS = ["����", "�������", "����", "����", "����", "����", "����", "����"];

export default function Profile() {
  const { user, logout, updateProfile, changePassword } = useAuth();
  const navigate = useNavigate();
  const [journey, setJourney] = useState<Journey | null>(null);

  const [displayName, setDisplayName] = useState(user?.displayName ?? "");
  const [nameStatus, setNameStatus] = useState<"idle" | "saving" | "saved" | "error">("idle");
  const [avatarStatus, setAvatarStatus] = useState<"idle" | "saving">("idle");

  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [passwordError, setPasswordError] = useState<string | null>(null);
  const [passwordStatus, setPasswordStatus] = useState<"idle" | "saving" | "saved">("idle");

  const [themeStatus, setThemeStatus] = useState<"idle" | "saving">("idle");

  useEffect(() => {
    api.journey().then(setJourney).catch(() => {});
  }, []);

  if (!user) return null;

  const saveDisplayName = async (e: FormEvent) => {
    e.preventDefault();
    if (!displayName.trim() || displayName === user.displayName) return;
    setNameStatus("saving");
    try {
      await updateProfile({ displayName: displayName.trim() });
      setNameStatus("saved");
    } catch {
      setNameStatus("error");
    }
  };

  const pickAvatar = async (avatar: string) => {
    if (avatar === user.avatar) return;
    setAvatarStatus("saving");
    await updateProfile({ avatar }).catch(() => {});
    setAvatarStatus("idle");
  };

  const submitPasswordChange = async (e: FormEvent) => {
    e.preventDefault();
    setPasswordError(null);
    if (newPassword.length < 8) {
      setPasswordError("New password must be at least 8 characters.");
      return;
    }
    if (newPassword !== confirmPassword) {
      setPasswordError("New passwords don't match.");
      return;
    }
    setPasswordStatus("saving");
    try {
      await changePassword(currentPassword, newPassword);
      setCurrentPassword("");
      setNewPassword("");
      setConfirmPassword("");
      setPasswordStatus("saved");
    } catch (err) {
      setPasswordError(err instanceof ApiError ? err.message : "Something went wrong.");
      setPasswordStatus("idle");
    }
  };

  const toggleTheme = async () => {
    if (themeStatus === "saving") return;
    setThemeStatus("saving");
    await updateProfile({ theme: user.theme === "dark" ? "light" : "dark" }).catch(() => {});
    setThemeStatus("idle");
  };

  const handleLogout = async () => {
    await logout();
    navigate("/welcome", { viewTransition: true });
  };

  const memberSince = new Date(user.createdAt).toLocaleDateString(undefined, {
    month: "long",
    year: "numeric",
  });

  return (
    <div className="page">
      <header className="profile-header enter">
        <div className="profile-avatar" aria-hidden="true">
          {user.avatar}
        </div>
        <div>
          <h1>{user.displayName}</h1>
          <p className="character-role">
            {user.email} · Reading since {memberSince}
          </p>
        </div>
      </header>

      {journey && (
        <section className="journey-summary" style={{ marginTop: "2rem" }}>
          <div className="journey-stat">
            <div className="journey-stat-value">{journey.summary.storiesCompleted}</div>
            <div className="journey-stat-label">
              {journey.summary.storiesCompleted === 1
                ? "story journeyed through"
                : "stories journeyed through"}
            </div>
          </div>
          <div className="journey-stat">
            <div className="journey-stat-value">{journey.summary.storiesInProgress}</div>
            <div className="journey-stat-label">
              {journey.summary.storiesInProgress === 1
                ? "story on the path"
                : "stories on the path"}
            </div>
          </div>
          <div className="journey-stat">
            <div className="journey-stat-value">{journey.summary.chaptersRead}</div>
            <div className="journey-stat-label">
              {journey.summary.chaptersRead === 1 ? "chapter read" : "chapters read"}
            </div>
          </div>
        </section>
      )}

      <section>
        <h2 className="section-heading">Avatar</h2>
        <div className="avatar-picker" role="group" aria-label="Choose an avatar">
          {AVATARS.map((avatar) => (
            <button
              key={avatar}
              type="button"
              className={
                "avatar-option" + (avatar === user.avatar ? " avatar-option--selected" : "")
              }
              onClick={() => pickAvatar(avatar)}
              disabled={avatarStatus === "saving"}
              aria-pressed={avatar === user.avatar}
              aria-label={`Use ${avatar} as your avatar`}
            >
              {avatar}
            </button>
          ))}
        </div>
      </section>

      <section>
        <h2 className="section-heading">Appearance</h2>
        <div className="theme-toggle-row">
          <div className="theme-toggle-copy">
            <p className="theme-toggle-label">Dark mode</p>
            <p className="theme-toggle-desc">Read by lamp-light instead of paper.</p>
          </div>
          <button
            type="button"
            role="switch"
            aria-checked={user.theme === "dark"}
            aria-label="Dark mode"
            className="theme-switch"
            onClick={toggleTheme}
            disabled={themeStatus === "saving"}
          >
            <span className="theme-switch-thumb" aria-hidden="true" />
          </button>
        </div>
      </section>

      <section>
        <h2 className="section-heading">Name</h2>
        <form className="profile-form" onSubmit={saveDisplayName}>
          <div className="field field--inline">
            <label htmlFor="displayName" className="sr-only">
              Display name
            </label>
            <input
              id="displayName"
              type="text"
              value={displayName}
              onChange={(e) => {
                setDisplayName(e.target.value);
                setNameStatus("idle");
              }}
            />
            <button
              type="submit"
              className="button-secondary"
              disabled={!displayName.trim() || displayName === user.displayName}
            >
              Save
            </button>
          </div>
          {nameStatus === "saved" && <p className="field-help">Saved.</p>}
          {nameStatus === "error" && <p className="field-error">Couldn't save. Try again.</p>}
        </form>
      </section>

      <section>
        <h2 className="section-heading">Change password</h2>
        <form className="profile-form auth-form" onSubmit={submitPasswordChange}>
          {passwordError && (
            <p className="form-error" role="alert">
              {passwordError}
            </p>
          )}
          <div className="field">
            <label htmlFor="currentPassword">Current password</label>
            <input
              id="currentPassword"
              type="password"
              autoComplete="current-password"
              value={currentPassword}
              onChange={(e) => setCurrentPassword(e.target.value)}
              required
            />
          </div>
          <div className="field">
            <label htmlFor="newPassword">New password</label>
            <input
              id="newPassword"
              type="password"
              autoComplete="new-password"
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
              required
            />
          </div>
          <div className="field">
            <label htmlFor="confirmNewPassword">Confirm new password</label>
            <input
              id="confirmNewPassword"
              type="password"
              autoComplete="new-password"
              value={confirmPassword}
              onChange={(e) => setConfirmPassword(e.target.value)}
              required
            />
          </div>
          <button
            type="submit"
            className="button-secondary"
            disabled={passwordStatus === "saving"}
          >
            {passwordStatus === "saving" ? "Updating…" : "Update password"}
          </button>
          {passwordStatus === "saved" && <p className="field-help">Password updated.</p>}
        </form>
      </section>

      <section>
              <h2 className="section-heading">Help & Tour</h2>
              <button
                type="button"
                className="button-secondary"
                onClick={() => {
                  resetTour();
                  window.location.href = "/";
                }}
              >
                Restart App Tour
              </button>
            </section>

            <section>
              <button type="button" className="button-secondary" onClick={handleLogout}>
                Log out
              </button>
            </section>
    </div>
  );
}
