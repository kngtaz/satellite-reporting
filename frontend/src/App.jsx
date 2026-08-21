import React, { useEffect, useState } from 'react';
import {
  Alert, Brand, Button, Masthead, MastheadBrand, MastheadContent, MastheadMain,
  Page, PageSection, Spinner, Toolbar, ToolbarContent, ToolbarItem
} from '@patternfly/react-core';
import { api } from './services/api';
import LoginPage from './pages/LoginPage';
import DashboardPage from './pages/DashboardPage';

export default function App() {
  const [user, setUser] = useState(undefined);
  const [error, setError] = useState(null);

  useEffect(() => {
    api.session().then(setUser).catch(() => setUser(null));
  }, []);

  if (user === undefined) {
    return <Page><PageSection><Spinner aria-label="Loading" /></PageSection></Page>;
  }

  if (!user) return <LoginPage onLogin={setUser} />;

  const logout = async () => {
    try { await api.logout(); setUser(null); }
    catch (e) { setError(e.message); }
  };

  const header = (
    <Masthead>
      <MastheadMain>
        <MastheadBrand>
          <Brand src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='210' height='40'%3E%3Ctext x='0' y='27' font-family='Arial' font-size='20' fill='white'%3EEnterprise Reporting%3C/text%3E%3C/svg%3E" alt="Enterprise Reporting" />
        </MastheadBrand>
      </MastheadMain>
      <MastheadContent>
        <Toolbar><ToolbarContent>
          <ToolbarItem>{user.display_name}</ToolbarItem>
          <ToolbarItem><Button variant="secondary" onClick={logout}>Log out</Button></ToolbarItem>
        </ToolbarContent></Toolbar>
      </MastheadContent>
    </Masthead>
  );

  return (
    <Page masthead={header}>
      {error && <PageSection><Alert variant="danger" title={error} /></PageSection>}
      <DashboardPage />
    </Page>
  );
}
