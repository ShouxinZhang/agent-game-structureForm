import './globals.css';

export const metadata = {
  title: '重生游戏世界：升级系统',
  description: '武侠妖怪世界闯关游戏，主角拥有作弊升级系统。'
};

export default function RootLayout({ children }) {
  return (
    <html lang="zh-CN">
      <body>{children}</body>
    </html>
  );
}
