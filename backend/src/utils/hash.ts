import bcrypt from 'bcryptjs';

const COST = 12;

export const hashPassword = (password: string) => bcrypt.hash(password, COST);

export const comparePassword = (password: string, hash: string) =>
  bcrypt.compare(password, hash);

// Compared against when the email is unknown, so response time doesn't reveal it
export const DUMMY_HASH = bcrypt.hashSync('dummy-password-for-timing', COST);