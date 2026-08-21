import React, { useState } from 'react';
import {
  Alert, Button, Form, FormGroup, LoginForm, LoginMainFooterBandItem,
  LoginPage, TextInput
} from '@patternfly/react-core';
import { api } from '../services/api';

export default function Login({ onLogin }) {
  const [username, setUsername] = useState('admin@example.test');
  const [password, setPassword] = useState('ChangeMe123!');
  const [error, setError] = useState(null);
  const [busy, setBusy] = useState(false);

  const submit = async (event) => {
    event.preventDefault(); setBusy(true); setError(null);
    try { onLogin(await api.login(username, password)); }
    catch (e) { setError(e.message); }
    finally { setBusy(false); }
  };

  return (
    <LoginPage
      loginTitle="Log in to Enterprise Reporting"
      loginSubtitle="Use your enterprise directory credentials"
      footerListVariants="inline"
      textContent="Satellite-aligned reporting and consolidation"
    >
      {error && <Alert isInline variant="danger" title="Authentication failed">{error}</Alert>}
      <form onSubmit={submit}>
        <Form>
          <FormGroup label="Username" isRequired fieldId="username">
            <TextInput id="username" value={username} onChange={(_e, v) => setUsername(v)} />
          </FormGroup>
          <FormGroup label="Password" isRequired fieldId="password">
            <TextInput id="password" type="password" value={password} onChange={(_e, v) => setPassword(v)} />
          </FormGroup>
          <Button type="submit" variant="primary" isBlock isLoading={busy}>Log in</Button>
        </Form>
      </form>
      <LoginMainFooterBandItem>AD / IdM / LDAP capable</LoginMainFooterBandItem>
    </LoginPage>
  );
}
