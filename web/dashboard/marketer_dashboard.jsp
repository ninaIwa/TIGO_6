<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
if (!"Marketer".equals(session.getAttribute("authRole"))) {
    response.sendRedirect(request.getContextPath()
            + "/LOGIN/LoginForm.jsp");
    return;
}
request.setAttribute("pageTitle", "Overview");
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <title>Overview | TIGO Marketer</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <script src="${pageContext.request.contextPath}/assets/js/script.js" defer></script>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="admin-dashboard marketer-dashboard">
<jsp:include page="/window/marketer_window.jsp" />

<section class="marketer-hero" id="overview" aria-label="Workspace introduction">
  <div class="marketer-hero-copy">
    <p class="admin-eyebrow">TIGO · Marketer workspace</p>
    <h1>Journeys with <em>purpose.</em></h1>
    <p>Track published travel offerings and stay close to upcoming departures.</p>
  </div>
  <div class="marketer-hero-note">
    <span>SEASON IN FOCUS</span>
    <strong>Monsoon escapes</strong>
    <small>Malaysia · 2026 / 2027</small>
  </div>
</section>

<header class="admin-page-heading marketer-dashboard-heading">
  <div>
    <p class="admin-eyebrow">Your business at a glance</p>
    <h1>Good morning, <em><c:out value="${sessionScope.authName}" default="Marketer" />.</em></h1>
    <p>Performance and booking information for your marketer workspace.</p>
  </div>
</header>

<section class="admin-summary-grid" aria-label="Marketer summary">
  <article class="admin-summary-card"><span>Total revenue</span><strong>RM 386K</strong><small>From recorded bookings</small></article>
  <article class="admin-summary-card"><span>Active packages</span><strong>12</strong><small>Published and available</small></article>
  <article class="admin-summary-card"><span>Total bookings</span><strong>284</strong><small>Across active packages</small></article>
  <article class="admin-summary-card"><span>Upcoming trips</span><strong>11</strong><small>Departures in the next 90 days</small></article>
</section>

<div class="admin-layout">
  <section class="admin-panel admin-panel-pad" aria-labelledby="trends-title">
    <div class="admin-section-heading">
      <div><h2 id="trends-title">Booking trends</h2><p>Monthly bookings · 2026</p></div>
      <span class="marketer-chart-total">284 bookings</span>
    </div>
    <div class="admin-chart marketer-chart" role="img" aria-label="Monthly booking trend, rising through the year">
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:42%"></span><span class="admin-chart-label">Jan</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:50%"></span><span class="admin-chart-label">Feb</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:46%"></span><span class="admin-chart-label">Mar</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:58%"></span><span class="admin-chart-label">Apr</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:64%"></span><span class="admin-chart-label">May</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:60%"></span><span class="admin-chart-label">Jun</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:72%"></span><span class="admin-chart-label">Jul</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:79%"></span><span class="admin-chart-label">Aug</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:74%"></span><span class="admin-chart-label">Sep</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:85%"></span><span class="admin-chart-label">Oct</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:91%"></span><span class="admin-chart-label">Nov</span></div>
      <div class="admin-chart-column"><span class="admin-chart-bar" style="height:100%"></span><span class="admin-chart-label">Dec</span></div>
    </div>
  </section>
  <section class="admin-panel admin-panel-pad" aria-labelledby="performance-title">
    <div class="admin-section-heading"><div><h2 id="performance-title">Package performance</h2><p>Bookings by published package</p></div></div>
    <div class="admin-ranking">
      <div class="admin-ranking-item"><div class="admin-ranking-head"><strong>Island of Legends</strong><span>86 bookings</span></div><div class="admin-progress"><span style="width:100%"></span></div></div>
      <div class="admin-ranking-item"><div class="admin-ranking-head"><strong>Edge of the Wild</strong><span>68 bookings</span></div><div class="admin-progress"><span style="width:79%"></span></div></div>
      <div class="admin-ranking-item"><div class="admin-ranking-head"><strong>Where the Tide Turns</strong><span>54 bookings</span></div><div class="admin-progress"><span style="width:63%"></span></div></div>
      <div class="admin-ranking-item"><div class="admin-ranking-head"><strong>Quieter Kind of Wild</strong><span>42 bookings</span></div><div class="admin-progress"><span style="width:49%"></span></div></div>
    </div>
  </section>
</div>

<section class="admin-panel marketer-recent-panel" id="packages" aria-labelledby="packages-title">
  <div class="admin-panel-pad">
    <div class="admin-section-heading"><div><h2 id="packages-title">Published packages</h2><p>Review package details and current availability. Use Package Management to add or update offerings.</p></div></div>
  </div>
  <div class="admin-table-wrap">
    <table class="admin-table marketer-table">
      <thead><tr><th>Package</th><th>Location</th><th>Price</th><th>Duration</th><th>Capacity</th><th>Availability</th></tr></thead>
      <tbody>
        <tr><td>Island of Legends</td><td>Langkawi, Kedah</td><td>RM 1,280</td><td>4D / 3N</td><td>20 pax</td><td><span class="admin-status" data-status="Live">Available</span></td></tr>
        <tr><td>Edge of the Wild</td><td>Kota Kinabalu, Sabah</td><td>RM 2,450</td><td>5D / 4N</td><td>16 pax</td><td><span class="admin-status" data-status="Live">Available</span></td></tr>
        <tr><td>Where the Tide Turns</td><td>Terengganu</td><td>RM 1,760</td><td>4D / 3N</td><td>18 pax</td><td><span class="admin-status" data-status="Live">Available</span></td></tr>
        <tr><td>Quieter Kind of Wild</td><td>Cameron Highlands</td><td>RM 1,050</td><td>3D / 2N</td><td>14 pax</td><td><span class="admin-status" data-status="Live">Available</span></td></tr>
      </tbody>
    </table>
  </div>
</section>

<section class="admin-panel marketer-recent-panel" id="trip-schedules" aria-labelledby="trips-title">
  <div class="admin-panel-pad"><div class="admin-section-heading"><div><h2 id="trips-title">Upcoming trip schedules</h2><p>Published departures and saved itineraries</p></div></div></div>
  <div class="admin-table-wrap">
    <table class="admin-table marketer-table">
      <thead><tr><th>Package</th><th>Departure</th><th>Destination</th><th>Schedule status</th></tr></thead>
      <tbody>
        <tr><td>Island of Legends</td><td>12–15 Mar 2027</td><td>Langkawi, Kedah</td><td><span class="admin-status" data-status="Confirmed">Upcoming</span></td></tr>
        <tr><td>Edge of the Wild</td><td>8–12 Apr 2027</td><td>Kota Kinabalu, Sabah</td><td><span class="admin-status" data-status="Confirmed">Upcoming</span></td></tr>
      </tbody>
    </table>
  </div>
</section>

<section class="admin-panel marketer-recent-panel" id="bookings" aria-labelledby="bookings-title">
  <div class="admin-panel-pad">
    <div class="admin-section-heading">
      <div><h2 id="bookings-title">Recent bookings</h2><p>Customer, reservation and payment information</p></div>
      <a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/BOOKING/viewBoooking.jsp">View bookings</a>
    </div>
  </div>
  <div class="admin-table-wrap">
    <table class="admin-table marketer-table">
      <thead><tr><th>Booking ID</th><th>Customer</th><th>Package</th><th>Travel date</th><th>Booking status</th><th>Payment status</th></tr></thead>
      <tbody>
        <tr><td>#BK-10482</td><td>Nur Aisyah</td><td>Island of Legends</td><td>12 Mar 2027</td><td><span class="admin-status" data-status="Confirmed">Confirmed</span></td><td><span class="admin-status" data-status="Paid">Paid</span></td></tr>
        <tr><td>#BK-10481</td><td>Ravi Kumar</td><td>Edge of the Wild</td><td>8 Apr 2027</td><td><span class="admin-status" data-status="Pending">Pending</span></td><td><span class="admin-status" data-status="Awaiting Payment">Deposit due</span></td></tr>
        <tr><td>#BK-10480</td><td>Farah Hassan</td><td>Quieter Kind of Wild</td><td>20 Apr 2027</td><td><span class="admin-status" data-status="Confirmed">Confirmed</span></td><td><span class="admin-status" data-status="Paid">Paid</span></td></tr>
      </tbody>
    </table>
  </div>
</section>

<section class="admin-panel marketer-recent-panel" id="payments" aria-labelledby="payments-title">
  <div class="admin-panel-pad"><div class="admin-section-heading"><div><h2 id="payments-title">Payment information</h2><p>Read-only payment status for bookings</p></div></div></div>
  <div class="admin-table-wrap">
    <table class="admin-table marketer-table">
      <thead><tr><th>Booking ID</th><th>Customer</th><th>Amount</th><th>Payment status</th></tr></thead>
      <tbody>
        <tr><td>#BK-10482</td><td>Nur Aisyah</td><td>RM 5,120</td><td><span class="admin-status" data-status="Paid">Paid</span></td></tr>
        <tr><td>#BK-10481</td><td>Ravi Kumar</td><td>RM 4,900</td><td><span class="admin-status" data-status="Awaiting Payment">Deposit due</span></td></tr>
        <tr><td>#BK-10480</td><td>Farah Hassan</td><td>RM 2,670</td><td><span class="admin-status" data-status="Paid">Paid</span></td></tr>
      </tbody>
    </table>
  </div>
</section>

<section class="admin-panel admin-panel-pad marketer-recent-panel" id="profile" aria-labelledby="profile-title">
  <div class="admin-section-heading"><div><h2 id="profile-title">Profile</h2><p>Your signed-in marketer account</p></div></div>
  <dl class="admin-detail-grid">
    <div><dt>Name</dt><dd><c:out value="${sessionScope.authName}" default="Marketer" /></dd></div>
    <div><dt>Email</dt><dd><c:out value="${sessionScope.authEmail}" default="Not available" /></dd></div>
    <div><dt>Role</dt><dd>Marketer</dd></div>
  </dl>
</section>
</div>
</main>
</body>
</html>
