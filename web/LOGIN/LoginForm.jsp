<%-- 
    Document   : LoginForm
    Created on : Dec 15, 2026, 5:01:54 AM
    Author     : User
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
String authMessage = (String) request.getAttribute("authMessage");
if (authMessage == null) {
  authMessage = (String) session.getAttribute("authMessage");
}
if (authMessage == null) {
  authMessage = "";
}
session.removeAttribute("authMessage");
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <meta name="description" content="Sign in to continue exploring remarkable destinations and unforgettable journeys with TIGO.">
  <title>Sign In | TIGO Travel &amp; Tours</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  
  <script src="${pageContext.request.contextPath}/assets/js/js.js" defer></script>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="auth-page">
  <header class="site-header">
    <nav class="navigation page-gutter" aria-label="Main navigation">
      <a class="brand" href="${pageContext.request.contextPath}/index.jsp" aria-label="TIGO Travel and Tours home">
        <span class="brand-mark" aria-hidden="true">T</span>
        <span class="brand-copy"><span class="brand-name">TIGO</span><span class="brand-caption">TRAVEL &amp; TOURS</span></span>
      </a>
      <button class="menu-toggle" type="button" aria-expanded="false" aria-controls="primary-menu" aria-label="Open navigation menu">
        <span></span><span></span>
      </button>
      <div class="navigation-menu" id="primary-menu">
        <a class="navigation-link" href="${pageContext.request.contextPath}/index.jsp">Home</a>
        <a class="navigation-link" href="${pageContext.request.contextPath}/index.jsp#packages">Packages</a>
        <a class="navigation-link" href="${pageContext.request.contextPath}/index.jsp#reviews">Reviews</a>
        <div class="navigation-actions">
          <a class="login-link" href="${pageContext.request.contextPath}/LOGIN/LoginForm.jsp" aria-current="page">Login</a>
          <a class="button button-small button-gold" href="${pageContext.request.contextPath}/REGISTER/RegisterForm.jsp">Sign Up</a>
        </div>
      </div>
    </nav>
  </header>

  <main class="auth-stage auth-login-stage">
    <div class="auth-backdrop" aria-hidden="true"></div>
    <div class="auth-layout">
      <section class="auth-intro" aria-labelledby="login-title">
        <p class="auth-kicker"><span class="auth-rule" aria-hidden="true"></span> A JOURNEY, REVISITED</p>
        <p class="auth-edition">TIGO TRAVEL JOURNAL <span>—</span> 01 / 04</p>
        <div>
          <p class="auth-eyebrow">WELCOME BACK</p>
          <h1 id="login-title">Your Journey<br><em>Awaits.</em></h1>
          <p class="auth-description">Sign in to continue exploring remarkable destinations and unforgettable journeys with TIGO.</p>
        </div>
        <p class="auth-caption"><span aria-hidden="true"></span> THE OPEN WATER &nbsp;·&nbsp; FIND YOUR HORIZON</p>
      </section>

      <section class="auth-panel" aria-label="Sign in to your account">
        <div class="auth-panel-heading">
          <p class="auth-eyebrow">YOUR NEXT CHAPTER</p>
          <h2>Sign in</h2>
          <p>Pick up where your next great journey begins.</p>
        </div>
        <form class="auth-form" method="post" action="${pageContext.request.contextPath}/authHandler">
          <input type="hidden" name="operation" value="login">
          <label class="auth-field">
            <span>Email address</span>
            <input type="email" name="email" autocomplete="email" placeholder="you@example.com" required>
          </label>
          <label class="auth-field">
            <span>Password</span>
            <span class="auth-password-wrap">
              <input type="password" name="password" autocomplete="current-password" placeholder="Enter your password" required data-password-input>
              <button class="password-toggle" type="button" aria-label="Show password" aria-pressed="false" data-password-toggle>
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.2-6 9.5-6 9.5 6 9.5 6-3.2 6-9.5 6-9.5-6-9.5-6Z"/><circle cx="12" cy="12" r="2.7"/></svg>
              </button>
            </span>
          </label>
          <div class="auth-options">
            <label class="auth-check"><input type="checkbox" name="rememberMe"><span>Remember me</span></label>
            <a href="${pageContext.request.contextPath}/authHandler?operation=selectForgotPassword">Forgot password?</a>
          </div>
          <button class="auth-submit" type="submit">Sign In <span aria-hidden="true">↗</span></button>
          <p class="auth-feedback is-visible" role="status" aria-live="polite" data-form-feedback><%= authMessage %></p>
        </form>
        <p class="auth-switch">Don't have an account? <a href="${pageContext.request.contextPath}/REGISTER/RegisterForm.jsp">Register here</a></p>
        <p class="auth-switch">Explore a role preview:
          <a href="${pageContext.request.contextPath}/window/customer_window.jsp">Customer</a> ·
          <a href="${pageContext.request.contextPath}/window/admin_window.jsp">Admin</a> ·
          <a href="${pageContext.request.contextPath}/window/marketer_window.jsp">Marketer</a>
        </p>
        <div class="auth-panel-foot"><span>TRAVEL WELL. COME BACK DIFFERENT.</span><span class="auth-panel-line" aria-hidden="true"></span><span>TIGO JOURNAL</span></div>
      </section>
    </div>
  </main>
</body>
</html>
