<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.List,dao.AccountDAO,person.bean.admin,person.bean.customer,person.bean.marketer" %>
<%!
private String escapeHtml(String value) {
  if (value == null) {
    return "";
  }
  return value.replace("&", "&amp;")
      .replace("<", "&lt;")
      .replace(">", "&gt;")
      .replace("\"", "&quot;")
      .replace("'", "&#39;");
}
%>
<%
List<admin> adminAccounts =
    (List<admin>) request.getAttribute("adminAccounts");
List<customer> customerAccounts =
    (List<customer>) request.getAttribute("customerAccounts");
List<marketer> marketerAccounts =
    (List<marketer>) request.getAttribute("marketerAccounts");
if (adminAccounts == null || customerAccounts == null
    || marketerAccounts == null) {
  AccountDAO accountDAO = new AccountDAO();
  adminAccounts = accountDAO.findAllAdmins();
  customerAccounts = accountDAO.findAllCustomers();
  marketerAccounts = accountDAO.findAllMarketers();
}
Object accountMessageValue = request.getAttribute("accountMessage");
String accountMessage = accountMessageValue instanceof String
    ? (String) accountMessageValue : "";
Object authIdValue = session.getAttribute("authId");
int currentAdminId = authIdValue instanceof Integer
    ? (Integer) authIdValue : -1;
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>User Accounts | TIGO Admin</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <script src="${pageContext.request.contextPath}/assets/js/script.js" defer></script>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="admin-dashboard">
<% request.setAttribute("pageTitle", "User Accounts"); %>
<jsp:include page="/window/admin_window.jsp" />

<header class="admin-page-heading">
  <div>
    <p class="admin-eyebrow">Account directory</p>
    <h1>People &amp; <em>access.</em></h1>
    <p>Create and manage authorised Admin and Marketer accounts.</p>
  </div>
</header>

<% if (!accountMessage.isEmpty()) { %>
<p class="auth-feedback is-visible" role="status" aria-live="polite"><%= escapeHtml(accountMessage) %></p>
<% } %>

<section class="admin-summary-grid">
  <article class="admin-summary-card">
    <span>Customer accounts</span>
    <strong><%= customerAccounts.size() %></strong>
  </article>
  <article class="admin-summary-card">
    <span>Admin accounts</span>
    <strong><%= adminAccounts.size() %></strong>
  </article>
  <article class="admin-summary-card">
    <span>Marketer accounts</span>
    <strong><%= marketerAccounts.size() %></strong>
  </article>
</section>

<section class="admin-panel admin-panel-pad">
  <div class="admin-section-heading">
    <div>
      <h2>Create an account</h2>
      <p>Only authorised Admin users can create Admin or Marketer accounts.</p>
    </div>
  </div>
  <form method="post" action="${pageContext.request.contextPath}/authHandler">
    <input type="hidden" name="operation" value="createManagedAccount">
    <div class="admin-form-grid">
      <div class="admin-field">
        <label for="managed-role">Account role</label>
        <select id="managed-role" class="admin-form-control" name="role" required>
          <option value="Marketer">Marketer</option>
          <option value="Admin">Admin</option>
        </select>
      </div>
      <div class="admin-field">
        <label for="managed-name">Full name</label>
        <input id="managed-name" class="admin-form-control" name="fullName" required minlength="2">
      </div>
      <div class="admin-field">
        <label for="managed-phone">Phone number</label>
        <input id="managed-phone" class="admin-form-control" name="phone" type="tel" required pattern="\+?[0-9][0-9 ]{7,19}">
      </div>
      <div class="admin-field">
        <label for="managed-email">Email address</label>
        <input id="managed-email" class="admin-form-control" name="email" type="email" required>
      </div>
      <div class="admin-field">
        <label for="managed-password">Password</label>
        <input id="managed-password" class="admin-form-control" name="password" type="password" required minlength="8" maxlength="72">
      </div>
      <div class="admin-field">
        <label for="managed-confirm-password">Confirm password</label>
        <input id="managed-confirm-password" class="admin-form-control" name="confirmPassword" type="password" required minlength="8" maxlength="72">
      </div>
      <div class="admin-field">
        <label for="managed-status">Account status</label>
        <select id="managed-status" class="admin-form-control" name="accountStatus" required>
          <option value="Active">Active</option>
          <option value="Inactive">Inactive</option>
        </select>
      </div>
    </div>
    <div class="admin-form-actions">
      <button class="admin-button" type="submit">Create Account</button>
    </div>
  </form>
</section>

<section class="admin-panel">
  <div class="admin-panel-pad">
    <div class="admin-toolbar">
      <div class="admin-search">
        <input type="search" placeholder="Search name or email" data-admin-search="data-admin-row">
      </div>
    </div>
  </div>
  <div class="admin-table-wrap">
    <table class="admin-table">
      <thead>
        <tr>
          <th>Name</th>
          <th>Email</th>
          <th>Phone</th>
          <th>Role / ID</th>
          <th>Registration date</th>
          <th>Account status</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
<% for (admin account : adminAccounts) { %>
        <tr data-admin-row>
          <td><strong><%= escapeHtml(account.getFullName()) %></strong></td>
          <td><%= escapeHtml(account.getEmail()) %></td>
          <td><%= escapeHtml(account.getPhone()) %></td>
          <td>Admin<br><%= escapeHtml(account.getAdminCode()) %></td>
          <td><%= account.getRegistrationDate() == null ? "" : account.getRegistrationDate().toString() %></td>
          <td><span class="admin-status" data-status="<%= escapeHtml(account.getAccountStatus()) %>"><%= escapeHtml(account.getAccountStatus()) %></span></td>
          <td>
            <details>
              <summary>Edit account</summary>
              <form method="post" action="${pageContext.request.contextPath}/authHandler">
                <input type="hidden" name="operation" value="updateManagedAccount">
                <input type="hidden" name="role" value="Admin">
                <input type="hidden" name="accountId" value="<%= account.getAdminId() %>">
                <label>Full name<input class="admin-form-control" name="fullName" required minlength="2" value="<%= escapeHtml(account.getFullName()) %>"></label>
                <label>Phone<input class="admin-form-control" name="phone" type="tel" required pattern="\+?[0-9][0-9 ]{7,19}" value="<%= escapeHtml(account.getPhone()) %>"></label>
                <label>Email<input class="admin-form-control" name="email" type="email" required value="<%= escapeHtml(account.getEmail()) %>"></label>
                <label>Status
                  <select class="admin-form-control" name="accountStatus" <%= account.getAdminId() == currentAdminId ? "disabled" : "" %>>
                    <option value="Active" <%= "Active".equalsIgnoreCase(account.getAccountStatus()) ? "selected" : "" %>>Active</option>
                    <option value="Inactive" <%= "Inactive".equalsIgnoreCase(account.getAccountStatus()) ? "selected" : "" %>>Inactive</option>
                  </select>
                  <% if (account.getAdminId() == currentAdminId) { %>
                  <input type="hidden" name="accountStatus" value="<%= escapeHtml(account.getAccountStatus()) %>">
                  <% } %>
                </label>
                <button class="admin-button admin-button-small" type="submit">Save</button>
              </form>
            </details>
          </td>
        </tr>
<% } %>
<% for (customer account : customerAccounts) { %>
        <tr data-admin-row>
          <td><strong><%= escapeHtml(account.getFullName()) %></strong></td>
          <td><%= escapeHtml(account.getEmail()) %></td>
          <td><%= escapeHtml(account.getPhone()) %></td>
          <td>Customer<br><%= escapeHtml(account.getCustomerCode()) %></td>
          <td><%= account.getRegistrationDate() == null ? "" : account.getRegistrationDate().toString() %></td>
          <td><span class="admin-status" data-status="<%= escapeHtml(account.getAccountStatus()) %>"><%= escapeHtml(account.getAccountStatus()) %></span></td>
          <td>Customer account</td>
        </tr>
<% } %>
<% for (marketer account : marketerAccounts) { %>
        <tr data-admin-row>
          <td><strong><%= escapeHtml(account.getFullName()) %></strong></td>
          <td><%= escapeHtml(account.getEmail()) %></td>
          <td><%= escapeHtml(account.getPhone()) %></td>
          <td>Marketer<br>ID <%= account.getMarketerId() %></td>
          <td><%= account.getRegistrationDate() == null ? "" : account.getRegistrationDate().toString() %></td>
          <td><span class="admin-status" data-status="<%= escapeHtml(account.getAccountStatus()) %>"><%= escapeHtml(account.getAccountStatus()) %></span></td>
          <td>
            <details>
              <summary>Edit account</summary>
              <form method="post" action="${pageContext.request.contextPath}/authHandler">
                <input type="hidden" name="operation" value="updateManagedAccount">
                <input type="hidden" name="role" value="Marketer">
                <input type="hidden" name="accountId" value="<%= account.getMarketerId() %>">
                <label>Full name<input class="admin-form-control" name="fullName" required minlength="2" value="<%= escapeHtml(account.getFullName()) %>"></label>
                <label>Phone<input class="admin-form-control" name="phone" type="tel" required pattern="\+?[0-9][0-9 ]{7,19}" value="<%= escapeHtml(account.getPhone()) %>"></label>
                <label>Email<input class="admin-form-control" name="email" type="email" required value="<%= escapeHtml(account.getEmail()) %>"></label>
                <label>Status
                  <select class="admin-form-control" name="accountStatus">
                    <option value="Active" <%= "Active".equalsIgnoreCase(account.getAccountStatus()) ? "selected" : "" %>>Active</option>
                    <option value="Inactive" <%= "Inactive".equalsIgnoreCase(account.getAccountStatus()) ? "selected" : "" %>>Inactive</option>
                  </select>
                </label>
                <button class="admin-button admin-button-small" type="submit">Save</button>
              </form>
            </details>
          </td>
        </tr>
<% } %>
      </tbody>
    </table>
  </div>
</section>
</div>
</main>
</body>
</html>
