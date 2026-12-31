import { churchName } from './church-name.mjs';
import nodemailer from 'nodemailer';

export function recoveryMailConfig(env = process.env) {
  const sender = env.DFCCI_GMAIL_USER?.trim();
  const pass = env.DFCCI_GMAIL_APP_PASSWORD?.replace(/\s/g, '');
  const address = env.DFCCI_STAFF_RECOVERY_EMAIL?.trim().toLowerCase();
  const email = /^[^\s@<>]+@[^\s@<>]+\.[^\s@<>]+$/;
  if (!email.test(sender ?? '') || !email.test(address ?? '') || !pass) return null;
  return { sender, pass, address };
}

export function recoveryMessage(config, origin, code) {
  const link = new URL('/staff', origin);
  link.hash = new URLSearchParams({ recovery:code }).toString();
  return {
    from: config.sender,
    to: config.address,
    subject: `${churchName} staff recovery`,
    text: 'Open this one-time link to recover your staff username or reset your passphrase. It expires in 30 minutes.\n\n' +
      link.href + '\n\nIf you did not request recovery, you can ignore this email.',
  };
}

export async function sendRecoveryEmail(config, origin, code) {
  const transport = nodemailer.createTransport({
    host:'smtp.gmail.com', port:465, secure:true,
    auth:{ user:config.sender, pass:config.pass },
    connectionTimeout:10_000, greetingTimeout:10_000, socketTimeout:15_000,
  });
  await transport.sendMail(recoveryMessage(config, origin, code));
}
