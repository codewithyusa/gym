import app from './app';
import { env } from './config/env';
import { connectDB } from './config/db';

(async () => {
  await connectDB();
  app.listen(env.PORT, () => console.log(`YUSAGYM API on port ${env.PORT}`));
})();