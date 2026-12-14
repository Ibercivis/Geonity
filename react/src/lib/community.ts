/** Use the Web invitations to preserve Telegram's acquisition attribution. */
export function communityUrl(language: string): string {
  return language.toLowerCase().split(/[-_]/)[0] === 'es'
    ? 'https://t.me/+XqsG158rR8AzZTg0'
    : 'https://t.me/+wyazWQ7OYDwwM2Q0'
}
