<%-- 
    Document   : cancelBookingForm
    Created on : Dec 7, 2026, 11:01:56 PM
    Author     : User
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
String bookingId = request.getParameter("bookingId");
if (bookingId == null || !bookingId.matches("[A-Za-z0-9_-]{1,100}")) {
    bookingId = "";
}
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <title>Cancel Booking | TIGO Travel &amp; Tours</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
  <script src="${pageContext.request.contextPath}/assets/js/js.js" defer></script>
</head>
<body class="customer-dashboard">
<% request.setAttribute("pageTitle", "Cancel Booking"); %>
<jsp:include page="/window/customer_window.jsp" />
    <header class="td-page-heading">
      <p class="td-eyebrow">Manage your travel plans</p>
      <h1>Request a booking <em>cancellation.</em></h1>
      <p>Enter the booking ID to request cancellation. TIGO will verify ownership and eligibility before changing a booking.</p>
    </header>
    <section class="td-form-panel" aria-label="Cancel a booking">
      <form method="post" action="${pageContext.request.contextPath}/bookingHandler">
        <input type="hidden" name="operation" value="cancelBooking">
        <div class="td-field">
          <label for="cancel-booking-id">Booking ID <span aria-hidden="true">*</span></label>
          <input class="td-form-control" id="cancel-booking-id" name="bookingId" type="text" required maxlength="100" value="<%= bookingId %>">
        </div>
        <div class="td-form-actions">
          <button class="td-button" type="submit">Request Cancellation</button>
          <a class="td-button td-button-secondary" href="${pageContext.request.contextPath}/BOOKING/viewBoooking.jsp">Back to My Bookings</a>
        </div>
      </form>
    </section>
  </div>
</main>
</body>
</html>

