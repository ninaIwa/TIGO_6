<%-- 
    Document   : ResetPasswordForm
    Created on : Dec 15, 2026, 5:02:14 AM
    Author     : User
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
String resetToken = request.getParameter("resetToken");
if (resetToken == null) {
  resetToken = (String) request.getAttribute("resetToken");
}
if (resetToken == null) {
  resetToken = "";
}
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <title>Reset Password | TIGO Travel &amp; Tours</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <script src="${pageContext.request.contextPath}/assets/js/js.js" defer></script>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="auth-page">
  <header class="site-header">
    <nav class="navigation page-gutter" aria-label="Main navigation">
      <a class="brand" href="${pageContext.request.contextPath}/index.jsp">
        <span class="brand-mark" aria-hidden="true">T</span>
        <span class="brand-copy"><span class="brand-name">TIGO</span><span class="brand-caption">TRAVEL &amp; TOURS</span></span>
      </a>
      <div class="navigation-menu" id="primary-menu">
        <a class="navigation-link" href="${pageContext.request.contextPath}/index.jsp">Home</a>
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
      <section class="auth-intro" aria-labelledby="reset-title">
        <p class="auth-kicker"><span class="auth-rule" aria-hidden="true"></span> SECURE ACCOUNT RECOVERY</p>
        <div>
          <p class="auth-eyebrow">CHOOSE A NEW PASSWORD</p>
          <h1 id="reset-title">Reset Your<br><em>Password.</em></h1>
          <p class="auth-description">Use the secure link from your email to choose a new password.</p>
        </div>
      </section>
      <section class="auth-panel" aria-label="Reset your password">
        <div class="auth-panel-heading">
          <p class="auth-eyebrow">ONE-TIME SECURE LINK</p>
          <h2>Reset password</h2>
          <p>Your reset link expires after 15 minutes.</p>
        </div>
        <form class="auth-form" method="post" action="${pageContext.request.contextPath}/authHandler">
          <input type="hidden" name="operation" value="resetPassword">
          <input type="hidden" name="resetToken" value="<%= resetToken %>">
          <label class="auth-field">
            <span>New password</span>
            <input type="password" name="password" autocomplete="new-password" placeholder="Create a password" required minlength="8" maxlength="72">
          </label>
          <label class="auth-field">
            <span>Confirm password</span>
            <input type="password" name="confirmPassword" autocomplete="new-password" placeholder="Enter your password again" required minlength="8" maxlength="72">
          </label>
          <button class="auth-submit" type="submit">Reset password <span aria-hidden="true">↗</span></button>
          <p class="auth-feedback is-visible" role="status" aria-live="polite" data-form-feedback><%= request.getAttribute("authMessage") != null ? request.getAttribute("authMessage") : "" %></p>
        </form>
        <p class="auth-switch"><a href="${pageContext.request.contextPath}/LOGIN/LoginForm.jsp">Back to Sign In</a></p>
        <div class="auth-panel-foot"><span>TRAVEL WELL. COME BACK DIFFERENT.</span><span class="auth-panel-line" aria-hidden="true"></span><span>TIGO JOURNAL</span></div>
      </section>
    </div>
  </main>
</body>
</html>

