// Strips HTML tags, angle brackets and control characters from user text
export const cleanText = (value: string) =>
  value
    .replace(/<[^>]*>/g, '')
    .replace(/[<>]/g, '')
    .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, '')
    .trim();