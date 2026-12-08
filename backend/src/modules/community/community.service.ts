import { prisma } from '../../config/db';

type PostRow = {
  id: string;
  content: string;
  createdAt: Date;
  userId: string;
  user: { name: string };
  likes: { userId: string }[];
};

const include = {
  user: { select: { name: true } },
  likes: { select: { userId: true } },
} as const;

const toDto = (p: PostRow, me: string) => ({
  id: p.id,
  content: p.content,
  createdAt: p.createdAt.toISOString(),
  author: p.user.name,
  mine: p.userId === me,
  likes: p.likes.length,
  liked: p.likes.some((l) => l.userId === me),
});

export const list = async (me: string) => {
  const rows = await prisma.post.findMany({
    orderBy: { createdAt: 'desc' },
    take: 50,
    include,
  });
  return rows.map((r) => toDto(r, me));
};

export const create = async (me: string, content: string) => {
  const row = await prisma.post.create({
    data: { userId: me, content },
    include,
  });
  return toDto(row, me);
};

export const toggleLike = async (me: string, postId: string) => {
  const post = await prisma.post.findUnique({ where: { id: postId } });
  if (!post) return null;
  const key = { postId_userId: { postId, userId: me } };
  const existing = await prisma.postLike.findUnique({ where: key });
  if (existing) {
    await prisma.postLike.delete({ where: key });
  } else {
    await prisma.postLike.create({ data: { postId, userId: me } });
  }
  const likes = await prisma.postLike.count({ where: { postId } });
  return { liked: !existing, likes };
};

export const remove = async (me: string, postId: string) => {
  const r = await prisma.post.deleteMany({ where: { id: postId, userId: me } });
  return { deleted: r.count > 0 };
};