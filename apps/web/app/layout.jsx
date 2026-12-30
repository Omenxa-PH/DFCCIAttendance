import './globals.css';

export const metadata = {
  title: 'DFCCI Attendance',
  description: 'DFCCI worship service attendance and church directory.',
  icons: { icon: { url: '/dfcci-logo.jpg', type: 'image/jpeg', sizes: '360x360' } },
};

export default function RootLayout({ children }) {
  return <html lang="en"><body>{children}</body></html>;
}
