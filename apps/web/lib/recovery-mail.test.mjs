import assert from 'node:assert/strict';
import test from 'node:test';
import nodemailer from 'nodemailer';
import { recoveryMailConfig, recoveryMessage } from './recovery-mail.mjs';

test('Gmail recovery is opt-in and formats a private one-time link for the configured recipient', async () => {
  assert.equal(recoveryMailConfig({}), null);
  const config = recoveryMailConfig({
    DFCCI_GMAIL_USER:'sender@example.test',
    DFCCI_GMAIL_APP_PASSWORD:'abcd efgh ijkl mnop',
    DFCCI_STAFF_RECOVERY_EMAIL:'Staff@Example.Test',
  });
  assert.equal(config.pass, 'abcdefghijklmnop');
  const mail = recoveryMessage(config, 'https://office.example.test', 'synthetic-token');
  assert.equal(mail.to, 'staff@example.test');
  const transport = nodemailer.createTransport({ streamTransport:true, buffer:true });
  const result = await transport.sendMail(mail);
  assert.match(result.message.toString(), /To: staff@example.test/);
  const url = new URL(mail.text.match(/https:\/\/\S+/)[0]);
  assert.equal(url.pathname, '/staff');
  assert.equal(url.search, '');
  assert.equal(new URLSearchParams(url.hash.slice(1)).get('recovery'), 'synthetic-token');
});
