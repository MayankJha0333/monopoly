/**
 * Where the game server lives.
 * - Empty (the default): the same address as the page, as when the VM serves
 *   everything, or in dev where Vite passes /api and /socket.io along.
 * - Set VITE_SERVER_URL (e.g. https://api.rentrush.in) when the page is hosted
 *   somewhere else, such as Vercel.
 */
export const SERVER_URL = (import.meta.env.VITE_SERVER_URL ?? '').trim().replace(/\/+$/, '');
