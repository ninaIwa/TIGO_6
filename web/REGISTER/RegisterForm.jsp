<%-- 
    Document   : RegisterForm
    Created on : Dec 15, 2026, 9:30:36 PM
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
  <meta name="description" content="Join TIGO and discover remarkable destinations across Malaysia.">
  <title>Create an Account | TIGO Travel &amp; Tours</title>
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
          <a class="login-link" href="${pageContext.request.contextPath}/LOGIN/LoginForm.jsp">Login</a>
          <a class="button button-small button-gold" href="${pageContext.request.contextPath}/REGISTER/RegisterForm.jsp" aria-current="page">Sign Up</a>
        </div>
      </div>
    </nav>
  </header>

  <main class="auth-stage auth-register-stage">
    <div class="auth-backdrop" aria-hidden="true"></div>
    <div class="auth-layout">
      <section class="auth-intro" aria-labelledby="register-title">
        <p class="auth-kicker"><span class="auth-rule" aria-hidden="true"></span> BEYOND THE ORDINARY</p>
        <p class="auth-edition">TIGO TRAVEL JOURNAL <span>—</span> 02 / 04</p>
        <div>
          <p class="auth-eyebrow">BEGIN YOUR JOURNEY</p>
          <h1 id="register-title">Create Your<br><em>TIGO Account.</em></h1>
          <p class="auth-description">Join TIGO and discover remarkable destinations across Malaysia.</p>
        </div>
        <p class="auth-caption"><span aria-hidden="true"></span> CURATED WITH CARE &nbsp;·&nbsp; REMEMBERED FOREVER</p>
      </section>

      <section class="auth-panel auth-register-panel" aria-label="Create a TIGO account">
        <div class="auth-panel-heading">
          <p class="auth-eyebrow">A PLACE FOR YOUR NEXT STORY</p>
          <h2>Create account</h2>
          <p>Tell us a little about yourself to get started.</p>
        </div>
        <form class="auth-form auth-register-form" method="post" action="${pageContext.request.contextPath}/authHandler" data-register-form>
          <input type="hidden" name="operation" value="register">
          <label class="auth-field">
            <span>Full name</span>
            <input type="text" name="fullName" autocomplete="name" placeholder="Your full name" required minlength="2">
          </label>
          <label class="auth-field">
            <span>Phone number</span>
            <input type="tel" name="phone" autocomplete="tel" placeholder="+60 12 345 6789" required pattern="\+?[0-9][0-9 ]{7,19}">
          </label>
          <label class="auth-field">
            <span>Address</span>
            <input type="text" name="address" autocomplete="street-address" placeholder="Street address" required>
          </label>
          <label class="auth-field">
            <span>Email address</span>
            <input type="email" name="email" autocomplete="email" placeholder="you@example.com" required>
          </label>
          <label class="auth-field">
            <span>Password</span>
            <span class="auth-password-wrap">
              <input type="password" name="password" autocomplete="new-password" placeholder="Create a password" required minlength="8" maxlength="72" data-password-input data-strength-input>
              <button class="password-toggle" type="button" aria-label="Show password" aria-pressed="false" data-password-toggle>
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.2-6 9.5-6 9.5 6 9.5 6-3.2 6-9.5 6-9.5-6-9.5-6Z"/><circle cx="12" cy="12" r="2.7"/></svg>
              </button>
            </span>
            <span class="strength-meter" aria-hidden="true"><span data-strength-meter></span></span>
            <span class="strength-copy" data-strength-copy aria-live="polite">Password strength</span>
          </label>
          <label class="auth-field">
            <span>Confirm password</span>
            <span class="auth-password-wrap">
              <input type="password" name="confirmPassword" autocomplete="new-password" placeholder="Enter your password again" required data-password-input data-confirm-password>
              <button class="password-toggle" type="button" aria-label="Show password" aria-pressed="false" data-password-toggle>
                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2.5 12s3.2-6 9.5-6 9.5 6 9.5 6-3.2 6-9.5 6-9.5-6-9.5-6Z"/><circle cx="12" cy="12" r="2.7"/></svg>
              </button>
            </span>
          </label>
          <button class="auth-submit" type="submit">Create Account <span aria-hidden="true">↗</span></button>
          <p class="auth-feedback is-visible" role="status" aria-live="polite" data-form-feedback><%= authMessage %></p>
        </form>
        <p class="auth-switch">Already have an account? <a href="${pageContext.request.contextPath}/LOGIN/LoginForm.jsp">Sign In</a></p>
        <div class="auth-panel-foot"><span>TRAVEL WELL. COME BACK DIFFERENT.</span><span class="auth-panel-line" aria-hidden="true"></span><span>TIGO JOURNAL</span></div>
      </section>
    </div>
  </main>
</body>
</html>
