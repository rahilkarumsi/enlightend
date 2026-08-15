// Shared between the Library hub (linking to a collection) and the
// collection detail page (matching the URL back to an epic name), so
// the two can never drift out of sync with each other.
export function epicSlug(epic: string): string {
  return epic
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/(^-+|-+$)/g, "");
}
