<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Overview | TIGO Admin</title>
  <link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <script src="${pageContext.request.contextPath}/assets/js/script.js" defer></script>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="admin-dashboard">
<% request.setAttribute("pageTitle", "Overview"); %>
<jsp:include page="/window/admin_window.jsp" />

  
  
    
    
      <header class="admin-page-heading"><div><p class="admin-eyebrow">Business overview</p><h1>Good morning, <em>Aiman.</em></h1><p>Monitor TIGO's packages, bookings and revenue from one refined management view.</p></div><a class="admin-button" href="${pageContext.request.contextPath}/BUSINESS%20REPORT/admin_business_report.jsp">Generate Report</a></header>
      <section class="admin-summary-grid" aria-label="Business summary">
        <article class="admin-summary-card"><span>Live packages</span><strong>12</strong><small>+3 this season</small></article>
        <article class="admin-summary-card"><span>Total bookings</span><strong>284</strong><small>18 awaiting action</small></article>
        <article class="admin-summary-card"><span>Total revenue</span><strong>RM 386K</strong><small>+12.4% this year</small></article>
        <article class="admin-summary-card"><span>Registered customers</span><strong>1,248</strong><small>74 new customers</small></article>
      </section>
      <div class="admin-layout">
        <section class="admin-panel admin-panel-pad" aria-labelledby="revenue-title"><div class="admin-section-heading"><div><h2 id="revenue-title">Revenue overview</h2><p>Peak month: December · RM 42,800</p></div><strong class="tigo-inline-3c3979b691">RM 386,240</strong></div><div class="admin-chart" aria-label="Monthly revenue chart"><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-c8c8771d5b"></span><span class="admin-chart-label">Jan</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-2131180ec8"></span><span class="admin-chart-label">Feb</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-b2f47f8427"></span><span class="admin-chart-label">Mar</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-e7319693d9"></span><span class="admin-chart-label">Apr</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-ab9284721f"></span><span class="admin-chart-label">May</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-e7e6968428"></span><span class="admin-chart-label">Jun</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-117569e561"></span><span class="admin-chart-label">Jul</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-2526fa13b7"></span><span class="admin-chart-label">Aug</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-a492414611"></span><span class="admin-chart-label">Sep</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-23f689e217"></span><span class="admin-chart-label">Oct</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-fb86635a05"></span><span class="admin-chart-label">Nov</span></div><div class="admin-chart-column"><span class="admin-chart-bar tigo-inline-6226406815"></span><span class="admin-chart-label">Dec</span></div></div></section>
        <section class="admin-panel admin-panel-pad" aria-labelledby="popularity-title"><div class="admin-section-heading"><div><h2 id="popularity-title">Package popularity</h2><p>Ranked by confirmed bookings</p></div></div><div class="admin-ranking"><div class="admin-ranking-item"><div class="admin-ranking-head"><strong>Island of Legends</strong><span>86 bookings</span></div><div class="admin-progress"><span class="tigo-inline-0466783d98"></span></div></div><div class="admin-ranking-item"><div class="admin-ranking-head"><strong>Edge of the Wild</strong><span>68 bookings</span></div><div class="admin-progress"><span class="tigo-inline-0883be2438"></span></div></div><div class="admin-ranking-item"><div class="admin-ranking-head"><strong>Where the Tide Turns</strong><span>54 bookings</span></div><div class="admin-progress"><span class="tigo-inline-4b84ae59a7"></span></div></div><div class="admin-ranking-item"><div class="admin-ranking-head"><strong>Quieter Kind of Wild</strong><span>42 bookings</span></div><div class="admin-progress"><span class="tigo-inline-b6156d2ea8"></span></div></div></div></section>
      </div>
      <section class="admin-panel tigo-inline-86de7ac63a" aria-labelledby="recent-title"><div class="admin-panel-pad"><div class="admin-section-heading"><div><h2 id="recent-title">Recent bookings</h2><p>Latest travel reservations</p></div><a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/BOOKING/viewBookingForm.jsp">View All</a></div></div><div class="admin-table-wrap"><table class="admin-table"><thead><tr><th>Booking ID</th><th>Customer</th><th>Package</th><th>Booking date</th><th>Booking status</th><th>Payment status</th></tr></thead><tbody><tr><td>#BK-10482</td><td>Nur Aisyah</td><td>Island of Legends</td><td>28 Nov 2026</td><td><span class="admin-status" data-status="Confirmed">Confirmed</span></td><td><span class="admin-status" data-status="Paid">Paid</span></td></tr><tr><td>#BK-10481</td><td>Ravi Kumar</td><td>Edge of the Wild</td><td>27 Nov 2026</td><td><span class="admin-status" data-status="Pending">Pending</span></td><td><span class="admin-status" data-status="Awaiting Payment">Awaiting</span></td></tr><tr><td>#BK-10480</td><td>Farah Hassan</td><td>Quieter Kind of Wild</td><td>26 Nov 2026</td><td><span class="admin-status" data-status="Confirmed">Confirmed</span></td><td><span class="admin-status" data-status="Paid">Paid</span></td></tr></tbody></table></div></section>
    </div>
  </main>
  <div class="admin-toast" hidden data-admin-toast></div>
</body>
</html>
