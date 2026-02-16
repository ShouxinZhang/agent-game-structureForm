import { NextResponse } from 'next/server';
import { fightQuest } from '@/lib/game-service';

export const runtime = 'nodejs';

export async function POST(request) {
  try {
    const body = await request.json();
    const questId = Number(body?.questId);

    if (!Number.isInteger(questId) || questId <= 0) {
      return NextResponse.json({ error: 'questId 参数不合法' }, { status: 400 });
    }

    const result = fightQuest(questId);
    return NextResponse.json(result);
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 400 });
  }
}
