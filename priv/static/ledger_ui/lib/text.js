// Text helpers shared by the hooks that filter options on the client (not a hook: lives outside hooks/).

// Lowercase without diacritics, for accent-insensitive matching ("São" matches "sao").
export const norm = (s) => (s || "").normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase()
