import './globals.css';

export const metadata = {
  title: 'DFCCI Attendance',
  description: 'DFCCI worship service attendance and church directory.',
};

export default function RootLayout({ children }) {
  return <html lang="en"><body>{children}</body></html>;
}
