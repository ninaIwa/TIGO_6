<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
String authRole = (String) session.getAttribute("authRole");
if (!"Admin".equals(authRole)) {
    response.sendRedirect(request.getContextPath()
            + "/LOGIN/LoginForm.jsp");
    return;
}
String windowUri = request.getRequestURI();
if (windowUri.endsWith("/window/admin_window.jsp")) {
    response.sendRedirect(request.getContextPath()
            + "/dashboard/admin_dashboard.jsp");
    return;
}
String windowTitle = (String) request.getAttribute("pageTitle");
if (windowTitle == null) {
    windowTitle = "Administration";
}
%>
<aside class="admin-sidebar">
  <a class="admin-brand" href="${pageContext.request.contextPath}/dashboard/admin_dashboard.jsp"><span class="admin-brand-mark">T</span><span class="admin-brand-copy"><span class="admin-brand-name">TIGO</span><span class="admin-brand-caption">TRAVEL &amp; TOURS</span></span></a>
  <p class="admin-nav-label">Administration</p>
  <nav class="admin-nav">
    <a class="admin-nav-link <%= windowUri.endsWith("/admin_dashboard.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/dashboard/admin_dashboard.jsp"><span class="admin-nav-icon">⌂</span><span>Overview</span></a>
    <a class="admin-nav-link <%= windowUri.contains("/PACKAGE/") || windowUri.endsWith("/packageHandler") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/packageHandler?action=list"><span class="admin-nav-icon">◇</span><span>Packages</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/admin_schedules.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/SCHEDULES/admin_schedules.jsp"><span class="admin-nav-icon">◷</span><span>Schedules</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/admin_trip_schedules.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/TRIP%20SCHEDULES/admin_trip_schedules.jsp"><span class="admin-nav-icon">▤</span><span>Trip Schedules</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/viewBookingForm.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/BOOKING/viewBookingForm.jsp"><span class="admin-nav-icon">▣</span><span>Bookings</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/standardbookingForm.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp"><span class="admin-nav-icon">◇</span><span>Standard Booking</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/custombookingForm.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/BOOKING/custombookingForm.jsp"><span class="admin-nav-icon">◇</span><span>Custom Booking</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/admin_payments.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/PAYMENTS/admin_payments.jsp"><span class="admin-nav-icon">RM</span><span>Payments</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/admin_user_accounts.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/authHandler?operation=manageAccounts"><span class="admin-nav-icon">○</span><span>User Accounts</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/admin_business_report.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/BUSINESS%20REPORT/admin_business_report.jsp"><span class="admin-nav-icon">▥</span><span>Business Report</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/admin_seasonal_discount.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/SEASONAL%20DISCOUNT/admin_seasonal_discount.jsp"><span class="admin-nav-icon">✧</span><span>Seasonal Discount</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/admin_profile.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/PROFILE/admin_profile.jsp"><span class="admin-nav-icon">◎</span><span>Profile</span></a>
  </nav>
</aside>
<main class="admin-main">
  <header class="admin-topbar">
    <div class="admin-topbar-leading"><button class="admin-menu-toggle" type="button" aria-label="Toggle sidebar" data-admin-sidebar-toggle>☰</button><p class="admin-breadcrumb">Admin / <strong><%= windowTitle %></strong></p></div>
    <div class="admin-topbar-actions"><div class="admin-account"><span class="admin-avatar">AM</span><span class="admin-account-copy"><strong>Aiman Mahmud</strong><span>Administrator</span></span></div><a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/authHandler?operation=logout">Log out</a></div>
  </header>
  <div class="admin-content">
