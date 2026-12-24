<%-- 
    Document   : viewBoooking
    Created on : Dec 7, 2026, 7:17:23 PM
    Author     : User
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
String authRole = (String) session.getAttribute("authRole");
boolean adminBookingRole = "Admin".equals(authRole);
boolean marketerBookingRole = "Marketer".equals(authRole);
boolean customerBookingRole = "Customer".equals(authRole);
if (!adminBookingRole && !marketerBookingRole && !customerBookingRole) {
    response.sendRedirect(request.getContextPath() + "/LOGIN/LoginForm.jsp");
    return;
}
boolean staffBookingRole = adminBookingRole || marketerBookingRole;
String bookingPageClass = adminBookingRole ? "admin-dashboard"
        : marketerBookingRole ? "admin-dashboard marketer-dashboard"
        : "customer-dashboard";
request.setAttribute("pageTitle", staffBookingRole ? "Bookings" : "My Bookings");
String bookingWindow = adminBookingRole ? "/window/admin_window.jsp"
        : marketerBookingRole ? "/window/marketer_window.jsp"
        : "/window/customer_window.jsp";
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <meta name="description" content="Review TIGO Travel & Tours booking details.">
  <title><%= staffBookingRole ? "Bookings" : "My Bookings" %> | TIGO Travel &amp; Tours</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <script src="${pageContext.request.contextPath}/assets/js/js.js" defer></script>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="<%= bookingPageClass %>">
<%
request.getRequestDispatcher(bookingWindow).include(request, response);
%>
<% if (staffBookingRole) { %>
<header class="admin-page-heading"><div><p class="admin-eyebrow"><%= marketerBookingRole ? "Reservation overview" : "Reservation management" %></p><h1>Travel <em>bookings.</em></h1><p>Review standard reservations and custom trip negotiations.</p></div></header>
<section class="admin-summary-grid tigo-inline-6586fcf770"><article class="admin-summary-card"><span>Total bookings</span><strong>284</strong></article><article class="admin-summary-card"><span>Confirmed</span><strong>250</strong></article><article class="admin-summary-card"><span>Pending</span><strong>18</strong></article><article class="admin-summary-card"><span>Cancelled</span><strong>16</strong></article></section>
<section class="admin-panel">
  <div class="admin-panel-pad">
    <div class="admin-toolbar marketer-filter-toolbar">
      <label class="admin-search">
        <span class="marketer-visually-hidden">Search bookings</span>
        <input type="search" placeholder="Search booking, customer or package"
               data-admin-search="data-admin-row" data-marketer-search>
      </label>
      <label class="marketer-filter-label">Booking status
        <select class="admin-form-control" data-marketer-filter="booking">
          <option value="">All statuses</option>
          <option value="confirmed">Confirmed</option>
          <option value="pending">Pending</option>
          <option value="negotiating">Negotiating</option>
          <option value="cancelled">Cancelled</option>
        </select>
      </label>
      <label class="marketer-filter-label">Payment status
        <select class="admin-form-control" data-marketer-filter="payment">
          <option value="">All payments</option>
          <option value="paid">Paid</option>
          <option value="awaiting">Awaiting payment</option>
        </select>
      </label>
    </div>
  </div>
  <div class="admin-table-wrap">
    <table class="admin-table marketer-table">
      <thead><tr><th>Booking ID</th><th>Customer</th><th>Package</th><th>Type</th><th>Trip date</th><th>Pax</th><% if (adminBookingRole) { %><th>Total</th><% } %><th>Booking</th><th>Payment</th><% if (adminBookingRole) { %><th>Actions</th><% } %></tr></thead>
      <tbody>
        <tr data-admin-row data-marketer-row data-booking="confirmed" data-payment="paid">
          <td>#BK-10482</td><td>Nur Aisyah</td><td>Island of Legends</td><td>Standard</td><td>12 Mar 2027</td><td>4</td><% if (adminBookingRole) { %><td>RM 5,120</td><% } %>
          <td><span class="admin-status" data-status="Confirmed">Confirmed</span></td><td><span class="admin-status" data-status="Paid">Paid</span></td>
          <% if (adminBookingRole) { %><td><div class="admin-row-actions"><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="booking-details" data-dialog-title="Booking · BK-10482">View</button><button class="admin-button admin-button-small admin-button-danger" data-admin-delete="Booking BK-10482">Cancel</button></div></td><% } %>
        </tr>
        <tr data-admin-row data-marketer-row data-booking="pending" data-payment="awaiting">
          <td>#BK-10481</td><td>Ravi Kumar</td><td>Edge of the Wild</td><td>Standard</td><td>8 Apr 2027</td><td>2</td><% if (adminBookingRole) { %><td>RM 4,900</td><% } %>
          <td><span class="admin-status" data-status="Pending">Pending</span></td><td><span class="admin-status" data-status="Awaiting Payment">Deposit due</span></td>
          <% if (adminBookingRole) { %><td><div class="admin-row-actions"><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="booking-details" data-dialog-title="Booking · BK-10481">View</button><button class="admin-button admin-button-small admin-button-danger" data-admin-delete="Booking BK-10481">Cancel</button></div></td><% } %>
        </tr>
        <tr data-admin-row data-marketer-row data-booking="confirmed" data-payment="paid">
          <td>#BK-10480</td><td>Farah Hassan</td><td>Quieter Kind of Wild</td><td>Standard</td><td>20 Apr 2027</td><td>3</td><% if (adminBookingRole) { %><td>—</td><% } %>
          <td><span class="admin-status" data-status="Confirmed">Confirmed</span></td><td><span class="admin-status" data-status="Paid">Paid</span></td>
          <% if (adminBookingRole) { %><td><div class="admin-row-actions"><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="booking-details" data-dialog-title="Booking · BK-10480">View</button><button class="admin-button admin-button-small admin-button-danger" data-admin-delete="Booking BK-10480">Cancel</button></div></td><% } %>
        </tr>
        <tr data-admin-row data-marketer-row data-booking="negotiating" data-payment="awaiting">
          <td>#BK-10479</td><td>Meera L.</td><td>Private Sabah Escape</td><td>Custom</td><td>18–23 Jun 2027</td><td>8</td><% if (adminBookingRole) { %><td>RM 18,000 proposed</td><% } %>
          <td><span class="admin-status" data-status="Negotiating">Negotiating</span></td><td><span class="admin-status" data-status="Awaiting Payment">Not paid</span></td>
          <% if (adminBookingRole) { %><td><div class="admin-row-actions"><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="negotiation-details" data-dialog-title="Custom Booking · BK-10479">Review</button><button class="admin-button admin-button-small admin-button-danger" data-admin-delete="Booking BK-10479">Cancel</button></div></td><% } %>
        </tr>
        <tr data-admin-row data-marketer-row data-booking="cancelled" data-payment="awaiting">
          <td>#BK-10476</td><td>Daniel Wong</td><td>Where the Tide Turns</td><td>Standard</td><td>18 May 2027</td><td>2</td><% if (adminBookingRole) { %><td>—</td><% } %>
          <td><span class="admin-status" data-status="Cancelled">Cancelled</span></td><td><span class="admin-status" data-status="Awaiting Payment">Awaiting payment</span></td>
          <% if (adminBookingRole) { %><td><div class="admin-row-actions"><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="booking-details" data-dialog-title="Booking · BK-10476">View</button><button class="admin-button admin-button-small admin-button-danger" disabled>Cancel</button></div></td><% } %>
        </tr>
        <tr data-marketer-empty hidden><td colspan="<%= adminBookingRole ? 10 : 8 %>">No bookings match your search and filters.</td></tr>
      </tbody>
    </table>
  </div>
</section>
</div></main>
<% if (adminBookingRole) { %>
<dialog class="admin-dialog" id="booking-details"><div class="admin-dialog-head"><h2 data-admin-dialog-title>Booking Details</h2><button class="admin-dialog-close" data-admin-dialog-close>×</button></div><div class="admin-dialog-body"><dl class="admin-detail-grid"><div><dt>Customer</dt><dd>Nur Aisyah</dd></div><div><dt>Email</dt><dd>nur.aisyah@example.com</dd></div><div><dt>Booking ID</dt><dd>BK-10482</dd></div><div><dt>Booking type</dt><dd>Standard Booking</dd></div><div><dt>Package</dt><dd>Island of Legends</dd></div><div><dt>Trip date</dt><dd>12–15 March 2027</dd></div><div><dt>Participants</dt><dd>4 pax</dd></div><div><dt>Total price</dt><dd>RM 5,120</dd></div><div><dt>Booking status</dt><dd>Confirmed</dd></div><div><dt>Payment</dt><dd>Full payment · RM 5,120 paid</dd></div></dl></div><div class="admin-dialog-foot"><button class="admin-button admin-button-secondary" data-admin-dialog-close>Close</button><button class="admin-button" data-admin-dialog-open="status-form" data-dialog-title="Manage Booking Status">Update Status</button></div></dialog>
<dialog class="admin-dialog" id="negotiation-details"><div class="admin-dialog-head"><h2 data-admin-dialog-title>Custom Booking</h2><button class="admin-dialog-close" data-admin-dialog-close>×</button></div><div class="admin-dialog-body"><dl class="admin-detail-grid"><div><dt>Customer request</dt><dd>Private Sabah family escape</dd></div><div><dt>Destination</dt><dd>Kota Kinabalu &amp; Kinabalu Park</dd></div><div><dt>Requested date</dt><dd>18–23 June 2027</dd></div><div><dt>Participants</dt><dd>8 pax</dd></div><div><dt>Requirements</dt><dd>Private van, 4-star stay, halal meals</dd></div><div><dt>Proposed price</dt><dd>RM 18,000</dd></div><div><dt>Negotiation status</dt><dd>Negotiating</dd></div><div><dt>Admin response</dt><dd>Reviewing accommodation availability</dd></div></dl></div><div class="admin-dialog-foot"><button class="admin-button admin-button-secondary" data-admin-dialog-close>Close</button><form data-admin-demo-form="Negotiation response recorded in the frontend preview." method="dialog" class="tigo-inline-1169661891"><button class="admin-button" type="submit">Respond to Request</button></form></div></dialog>
<dialog class="admin-dialog" id="status-form"><form data-admin-demo-form="Booking status updated in the frontend preview." method="dialog"><div class="admin-dialog-head"><h2 data-admin-dialog-title>Manage Booking Status</h2><button class="admin-dialog-close" type="button" data-admin-dialog-close>×</button></div><div class="admin-dialog-body"><div class="admin-field"><label>Booking status</label><select class="admin-form-control"><option>Pending</option><option selected>Confirmed</option><option>Cancelled</option></select></div></div><div class="admin-dialog-foot"><button class="admin-button admin-button-secondary" type="button" data-admin-dialog-close>Cancel</button><button class="admin-button" type="submit">Save Status</button></div></form></dialog><div class="admin-toast" hidden data-admin-toast></div>
<% } %>
<% } else { %>
<header class="td-page-heading">
  <p class="td-eyebrow">Your travel journal</p>
  <h1>Every journey, <em>in one place.</em></h1>
  <p>Keep track of your upcoming escapes, booking details and payment information.</p>
</header>

<section class="td-summary-grid td-bookings-summary" aria-label="Booking totals">
  <article class="td-summary-card"><span>Total bookings</span><strong data-summary-total>0</strong></article>
  <article class="td-summary-card"><span>Confirmed</span><strong data-summary-confirmed>0</strong></article>
  <article class="td-summary-card"><span>Cancelled</span><strong data-summary-cancelled>0</strong></article>
</section>

<section aria-labelledby="bookings-heading">
  <div class="td-section-heading">
    <div><h2 id="bookings-heading">Your bookings</h2><p>Sample booking details for this frontend prototype.</p></div>
    <label class="td-search-wrap"><span class="visually-hidden">Search by package name or booking ID</span><input class="td-search" type="search" placeholder="Search bookings..." data-booking-search></label>
  </div>
  <div class="td-table-wrap" data-booking-table>
    <table class="td-booking-table">
      <thead><tr><th scope="col">Booking ID</th><th scope="col">Package</th><th scope="col">Start date</th><th scope="col">End date</th><th scope="col">Pax</th><th scope="col">Status</th><th scope="col">Payment</th><th scope="col">Actions</th></tr></thead>
      <tbody data-bookings-body>
        <tr data-booking-row data-booking-id="TIGO-24018" data-package-name="Island of Legends" data-dates="12–15 March 2027" data-pax="2" data-payment="Paid" data-amount="RM 2,560">
          <td class="td-booking-id" data-label="Booking ID">TIGO-24018</td><td data-label="Package">Island of Legends</td><td data-label="Start date">12 Mar 2027</td><td data-label="End date">15 Mar 2027</td><td data-label="Pax">2</td><td data-label="Status"><span class="td-status" data-booking-status data-status="Confirmed">Confirmed</span></td><td class="td-payment" data-label="Payment">Paid</td>
          <td data-label="Actions"><div class="td-row-actions"><button class="td-button td-button-secondary" type="button" data-booking-action="details">View Details</button><button class="td-button td-button-secondary" type="button" data-booking-action="payment">View Payment</button><% if (customerBookingRole) { %><a class="td-button td-button-danger" href="${pageContext.request.contextPath}/BOOKING/cancelBookingForm.jsp?bookingId=TIGO-24018">Cancel Booking</a><% } %></div></td>
        </tr>
        <tr data-booking-row data-booking-id="TIGO-23974" data-package-name="At the Edge of the Wild" data-dates="8–12 April 2027" data-pax="2" data-payment="Partially Paid" data-amount="RM 2,500 paid · RM 2,400 balance">
          <td class="td-booking-id" data-label="Booking ID">TIGO-23974</td><td data-label="Package">At the Edge of the Wild</td><td data-label="Start date">8 Apr 2027</td><td data-label="End date">12 Apr 2027</td><td data-label="Pax">2</td><td data-label="Status"><span class="td-status" data-booking-status data-status="Confirmed">Confirmed</span></td><td class="td-payment" data-label="Payment">Partially Paid</td>
          <td data-label="Actions"><div class="td-row-actions"><button class="td-button td-button-secondary" type="button" data-booking-action="details">View Details</button><button class="td-button td-button-secondary" type="button" data-booking-action="payment">View Payment</button><% if (customerBookingRole) { %><a class="td-button td-button-danger" href="${pageContext.request.contextPath}/BOOKING/cancelBookingForm.jsp?bookingId=TIGO-23974">Cancel Booking</a><% } %></div></td>
        </tr>
        <tr data-booking-row data-booking-id="TIGO-23120" data-package-name="A Quieter Kind of Wild" data-dates="21–23 May 2026" data-pax="3" data-payment="Refunded" data-amount="RM 2,670">
          <td class="td-booking-id" data-label="Booking ID">TIGO-23120</td><td data-label="Package">A Quieter Kind of Wild</td><td data-label="Start date">21 May 2026</td><td data-label="End date">23 May 2026</td><td data-label="Pax">3</td><td data-label="Status"><span class="td-status" data-booking-status data-status="Cancelled">Cancelled</span></td><td class="td-payment" data-label="Payment">Refunded</td>
          <td data-label="Actions"><div class="td-row-actions"><button class="td-button td-button-secondary" type="button" data-booking-action="details">View Details</button><button class="td-button td-button-secondary" type="button" data-booking-action="payment">View Payment</button><% if (customerBookingRole) { %><button class="td-button td-button-danger" type="button" disabled>Cancel Booking</button><% } %></div></td>
        </tr>
        <tr data-booking-row data-booking-id="TIGO-22902" data-package-name="Where the Tide Turns" data-dates="10–13 June 2025" data-pax="2" data-payment="Paid" data-amount="RM 3,180">
          <td class="td-booking-id" data-label="Booking ID">TIGO-22902</td><td data-label="Package">Where the Tide Turns</td><td data-label="Start date">10 Jun 2025</td><td data-label="End date">13 Jun 2025</td><td data-label="Pax">2</td><td data-label="Status"><span class="td-status" data-booking-status data-status="Completed">Completed</span></td><td class="td-payment" data-label="Payment">Paid</td>
          <td data-label="Actions"><div class="td-row-actions"><button class="td-button td-button-secondary" type="button" data-booking-action="details">View Details</button><button class="td-button td-button-secondary" type="button" data-booking-action="payment">View Payment</button><% if (customerBookingRole) { %><button class="td-button td-button-danger" type="button" disabled>Cancel Booking</button><% } %></div></td>
        </tr>
      </tbody>
    </table>
    <p class="td-table-empty" data-booking-search-empty>No bookings match your search. Try another package name or booking ID.</p>
  </div>
  <div class="td-no-bookings" data-no-bookings><p>You have no bookings yet. Browse packages to plan your first trip.</p><a class="td-button" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp">Browse Packages</a></div>
</section>
</div>
</main>

<dialog class="td-dialog" data-booking-dialog aria-labelledby="booking-dialog-title">
  <div class="td-dialog-content">
    <div class="td-dialog-head"><h2 data-booking-dialog-title id="booking-dialog-title">Booking details</h2><button class="td-dialog-close" type="button" aria-label="Close dialog" data-booking-dialog-close>×</button></div>
    <div class="td-dialog-body" data-booking-dialog-body></div>
    <div class="td-dialog-foot"><button class="td-button td-button-secondary" type="button" data-booking-dialog-close>Close</button></div>
  </div>
</dialog>
<div class="td-toast" role="status" aria-live="polite" data-customer-toast hidden></div>
<% } %>
</body>
</html>

