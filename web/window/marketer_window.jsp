<%-- 
    Document   : marketer_window
    Created on : Dec 7, 2026, 11:13:20 PM
    Author     : User
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
if (!"Marketer".equals(session.getAttribute("authRole"))) {
    response.sendRedirect(request.getContextPath()
            + "/LOGIN/LoginForm.jsp");
    return;
}
String windowUri = request.getRequestURI();
boolean standaloneWindow = request.getAttribute(
        javax.servlet.RequestDispatcher.INCLUDE_REQUEST_URI) == null
        && windowUri.endsWith("/window/marketer_window.jsp");
if (standaloneWindow) {
    request.getRequestDispatcher("/dashboard/marketer_dashboard.jsp")
            .forward(request, response);
    return;
}
String windowTitle = (String) request.getAttribute("pageTitle");
if (windowTitle == null) {
    windowTitle = "Marketer";
}
%>
<aside class="admin-sidebar" aria-label="Marketer sidebar">
  <a class="admin-brand" href="${pageContext.request.contextPath}/index.jsp" aria-label="TIGO homepage"><span class="admin-brand-mark">T</span><span class="admin-brand-copy"><span class="admin-brand-name">TIGO</span><span class="admin-brand-caption">TRAVEL &amp; TOURS</span></span></a>
  <p class="admin-nav-label">Marketer workspace</p>
  <nav class="admin-nav" aria-label="Marketer navigation">
    <a class="admin-nav-link <%= "Overview".equals(windowTitle) ? "is-active" : "" %>" href="${pageContext.request.contextPath}/dashboard/marketer_dashboard.jsp#overview"><span class="admin-nav-icon">⌂</span><span>Overview</span></a>
    <a class="admin-nav-link <%= windowUri.contains("/PACKAGE/") || windowUri.endsWith("/packageHandler") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/packageHandler?action=list"><span class="admin-nav-icon">◇</span><span>Packages</span></a>
    <a class="admin-nav-link" href="${pageContext.request.contextPath}/dashboard/marketer_dashboard.jsp#trip-schedules"><span class="admin-nav-icon">▤</span><span>Trip Schedules</span></a>
    <a class="admin-nav-link <%= windowUri.endsWith("/viewBoooking.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/BOOKING/viewBoooking.jsp"><span class="admin-nav-icon">▣</span><span>Bookings</span></a>
    <a class="admin-nav-link" href="${pageContext.request.contextPath}/dashboard/marketer_dashboard.jsp#payments"><span class="admin-nav-icon">RM</span><span>Payments</span></a>
    <a class="admin-nav-link" href="${pageContext.request.contextPath}/dashboard/marketer_dashboard.jsp#profile"><span class="admin-nav-icon">◎</span><span>Profile</span></a>
  </nav>
  <p class="admin-sidebar-note">Thoughtful journeys, carefully shared.</p>
</aside>
<main class="admin-main">
  <header class="admin-topbar">
    <div class="marketer-topbar-start"><button class="admin-menu-toggle" type="button" aria-label="Collapse sidebar" data-admin-sidebar-toggle>☰</button><p class="admin-breadcrumb">Marketer <span>/</span> <strong><%= windowTitle %></strong></p></div>
    <div class="admin-topbar-actions"><div class="admin-account"><span class="admin-avatar">AM</span><span class="admin-account-copy"><strong>Aiman Mahmud</strong><span>Marketer</span></span></div><a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/authHandler?operation=logout">Log out</a></div>
  </header>
  <div class="admin-content">
