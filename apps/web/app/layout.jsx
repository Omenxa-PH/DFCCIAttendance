import './globals.css';

export const metadata = {
  title: 'OneFlock · DFCCI',
  description: 'OneFlock worship service attendance and church directory.',
};

export default function RootLayout({ children }) {
  return <html lang="en"><body>{children}</body></html>;
}
