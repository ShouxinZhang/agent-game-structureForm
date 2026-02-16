import { NextResponse } from 'next/server';
import { toggleCheat } from '@/lib/game-service';

export const runtime = 'nodejs';

export async function POST(request) {
  try {
    const body = await request.json();
    const enabled = Boolean(body?.enabled);
    const state = toggleCheat(enabled);
    return NextResponse.json({ state });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 400 });
  }
}
