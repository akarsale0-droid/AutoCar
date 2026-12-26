import { Toaster } from "@/components/ui/sonner";
import { TooltipProvider } from "@/components/ui/tooltip";
import { Route, Switch } from "wouter";
import ErrorBoundary from "./components/ErrorBoundary";
import { ThemeProvider } from "./contexts/ThemeContext";
import { StoreProvider } from "./store";
import { Shell } from "./components/Layout";
import { HomePage, BrowsePage, CarDetailsPage } from "./pages/pages";
import { SellPage, FavoritesPage, ComparePage, ChatsPage, ProfilePage, NotificationsPage, AdminPage } from "./pages/more";
import NotFound from "./pages/NotFound";
import { Splash } from "./components/Splash";

function CarDetailRoute({ params }: { params: { id?: string } }) {
  return <CarDetailsPage id={Number(params.id ?? 0)} />;
}

function Router() {
  return (
    <Shell>
      <Switch>
        <Route path={"/"} component={HomePage} />
        <Route path={"/browse"} component={BrowsePage} />
        <Route path={"/car/:id"} component={CarDetailRoute} />
        <Route path={"/sell"} component={SellPage} />
        <Route path={"/favorites"} component={FavoritesPage} />
        <Route path={"/compare"} component={ComparePage} />
        <Route path={"/chats"} component={ChatsPage} />
        <Route path={"/profile"} component={ProfilePage} />
        <Route path={"/notifications"} component={NotificationsPage} />
        <Route path={"/admin"} component={AdminPage} />
        <Route path={"/404"} component={NotFound} />
        <Route component={NotFound} />
      </Switch>
    </Shell>
  );
}

function App() {
  return (
    <ErrorBoundary>
      <StoreProvider>
        <ThemeProvider defaultTheme="light" switchable>
          <TooltipProvider>
            <Toaster position="top-center" />
            <Splash />
            <Router />
          </TooltipProvider>
        </ThemeProvider>
      </StoreProvider>
    </ErrorBoundary>
  );
}

export default App;
