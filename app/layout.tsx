import type { Metadata, Viewport } from 'next';
import './style.css';
export const metadata: Metadata = { title: 'App Financeiro', description: 'Gestão financeira pessoal', manifest: '/manifest.webmanifest', appleWebApp: { capable: true, statusBarStyle: 'black-translucent' } };
export const viewport: Viewport = { themeColor: '#101216', width: 'device-width', initialScale: 1, viewportFit: "cover" };
export default function Layout({children}: Readonly<{children: React.ReactNode}>) { return <html lang="pt-BR"><body>{children}</body></html>; }
