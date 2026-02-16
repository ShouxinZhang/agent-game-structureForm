import { NextResponse } from 'next/server';
import { resetGame } from '@/lib/game-service';

export const runtime = 'nodejs';

export function POST() {
  try {
    const state = resetGame();
    return NextResponse.json({ state });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
