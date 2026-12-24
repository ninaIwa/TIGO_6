<%-- 
    Document   : customer_window
    Created on : Dec 7, 2026, 11:12:53 PM
    Author     : User
--%>

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
if (!"Customer".equals(session.getAttribute("authRole"))) {
    response.sendRedirect(request.getContextPath()
            + "/LOGIN/LoginForm.jsp");
    return;
}
String windowUri = request.getRequestURI();
boolean standaloneWindow = request.getAttribute(
        javax.servlet.RequestDispatcher.INCLUDE_REQUEST_URI) == null
        && windowUri.endsWith("/window/customer_window.jsp");
if (standaloneWindow) {
    request.getRequestDispatcher("/BOOKING/viewBoooking.jsp")
            .forward(request, response);
    return;
}
String windowTitle = (String) request.getAttribute("pageTitle");
if (windowTitle == null) {
    windowTitle = "Customer";
}
%>
<aside class="td-sidebar" aria-label="Customer sidebar">
  <a class="td-brand" href="${pageContext.request.contextPath}/index.jsp" aria-label="TIGO homepage"><span class="td-brand-mark" aria-hidden="true">T</span><span class="td-brand-copy"><span class="td-brand-name">TIGO</span><span class="td-brand-caption">TRAVEL &amp; TOURS</span></span></a>
  <p class="td-nav-label">Browse packages</p>
  <nav class="td-nav" aria-label="Customer dashboard">
    <a class="td-nav-link <%= windowUri.endsWith("/standardbookingForm.jsp") || windowUri.endsWith("/packageHandler") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/packageHandler?action=browse"><span class="td-nav-icon" aria-hidden="true">◇</span>Browse Packages</a>
    <a class="td-nav-link is-subnav <%= windowUri.endsWith("/standardbookingForm.jsp") || windowUri.endsWith("/packageHandler") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/packageHandler?action=browse"><span class="td-nav-icon" aria-hidden="true">·</span>Standard Booking</a>
    <a class="td-nav-link is-subnav <%= windowUri.endsWith("/custombookingForm.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/BOOKING/custombookingForm.jsp"><span class="td-nav-icon" aria-hidden="true">·</span>Custom Booking</a>
    <a class="td-nav-link <%= windowUri.endsWith("/viewBoooking.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/BOOKING/viewBoooking.jsp"><span class="td-nav-icon" aria-hidden="true">▤</span>My Bookings</a>
    <a class="td-nav-link <%= windowUri.endsWith("/cancelBookingForm.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/BOOKING/cancelBookingForm.jsp"><span class="td-nav-icon" aria-hidden="true">×</span>Cancel Booking</a>
    <a class="td-nav-link <%= windowUri.endsWith("/customer_personal_schedule.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/PERSONAL%20SCHEDULES/customer_personal_schedule.jsp"><span class="td-nav-icon" aria-hidden="true">◷</span>Personal Schedule</a>
    <a class="td-nav-link <%= windowUri.endsWith("/customer_payments.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/PAYMENTS/customer_payments.jsp"><span class="td-nav-icon" aria-hidden="true">◇</span>Payments</a>
    <a class="td-nav-link <%= windowUri.endsWith("/customer_reviews.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/REVIEW/customer_reviews.jsp"><span class="td-nav-icon" aria-hidden="true">☆</span>My Reviews</a>
    <a class="td-nav-link <%= windowUri.endsWith("/customer_seasonal_discount.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/SEASONAL%20DISCOUNT/customer_seasonal_discount.jsp"><span class="td-nav-icon" aria-hidden="true">✧</span>Seasonal Discount</a>
    <a class="td-nav-link <%= windowUri.endsWith("/customer_profile.jsp") ? "is-active" : "" %>" href="${pageContext.request.contextPath}/PROFILE/customer_profile.jsp"><span class="td-nav-icon" aria-hidden="true">○</span>Profile</a>
  </nav>
  <p class="td-sidebar-note">“The sea, once it casts its spell, holds one in its net of wonder forever.”</p>
</aside>
<main class="td-main">
  <header class="td-topbar">
    <p class="td-breadcrumb">Customer dashboard <span aria-hidden="true">/</span> <strong><%= windowTitle %></strong></p>
    <div class="td-topbar-actions"><div class="td-account"><span class="td-avatar" aria-hidden="true">AN</span><span class="td-account-copy"><strong>Aina Noor</strong><span>Customer</span></span></div><a class="td-button td-button-secondary td-logout" href="${pageContext.request.contextPath}/authHandler?operation=logout">Log out</a></div>
  </header>
  <div class="td-content">