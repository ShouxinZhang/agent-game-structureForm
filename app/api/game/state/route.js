import { NextResponse } from 'next/server';
import { getGameState } from '@/lib/game-service';

export const runtime = 'nodejs';

export function GET() {
  try {
    const state = getGameState();
    return NextResponse.json(state);
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
