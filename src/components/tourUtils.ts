/**
 * Tour utilities — separated from AppTour.tsx to satisfy React Fast Refresh
 * (oxlint rule: react/only-export-components).
 */

const TOUR_KEY = "enlightend-tour-completed";

export function hasCompletedTour(): boolean {
  if (typeof window === "undefined") return false;
  return localStorage.getItem(TOUR_KEY) === "true";
}

export function resetTour(): void {
  if (typeof window !== "undefined") {
    localStorage.removeItem(TOUR_KEY);
  }
}