<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <meta name="description" content="Plan a custom Malaysian journey with TIGO Travel & Tours.">
  <title>Custom Booking | TIGO Travel &amp; Tours</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  
  <script src="${pageContext.request.contextPath}/assets/js/script.js" defer></script>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/booking.css">
</head>
<%
String authRole = (String) session.getAttribute("authRole");
if (!"Admin".equals(authRole) && !"Customer".equals(authRole)) {
    response.sendError(HttpServletResponse.SC_FORBIDDEN);
    return;
}
boolean adminBookingRole = "Admin".equals(authRole);
String bookingPageClass = adminBookingRole
        ? "admin-dashboard" : "customer-dashboard";
request.setAttribute("pageTitle", "Custom Booking");
String bookingWindow = adminBookingRole
        ? "/window/admin_window.jsp" : "/window/customer_window.jsp";
%>
<body class="<%= bookingPageClass %>">
<%
request.getRequestDispatcher(bookingWindow).include(request, response);
%>

  

  
    
    
      <header class="td-page-heading">
        <p class="td-eyebrow">Made for your kind of elsewhere</p>
        <h1>Shape a journey of <em>your own.</em></h1>
        <p>Tell us what makes a trip meaningful to you. Share your preferred dates and details to prepare a custom trip request. This frontend preview will not submit or store it.</p>
      </header>
      <section class="td-form-panel" aria-label="Custom trip request form">
        <form method="post" action="${pageContext.request.contextPath}/bookingHandler" data-custom-booking-form data-server-submit="true">
          <input type="hidden" name="operation" value="customBooking">
          <div class="td-form-grid">
            <div class="td-field">
              <label for="custom-destination">Preferred destination <span aria-hidden="true">*</span></label>
              <input class="td-form-control" id="custom-destination" name="destination" type="text" placeholder="e.g. Langkawi, Sabah" required maxlength="100">
            </div>
            <div class="td-field">
              <label for="custom-participants">Number of participants <span aria-hidden="true">*</span></label>
              <input class="td-form-control" id="custom-participants" name="participants" type="number" min="1" max="50" value="2" required>
            </div>
            <div class="td-field">
              <label for="custom-start">Preferred start date <span aria-hidden="true">*</span></label>
              <input class="td-form-control" id="custom-start" name="startDate" type="date" required>
            </div>
            <div class="td-field">
              <label for="custom-end">Preferred end date <span aria-hidden="true">*</span></label>
              <input class="td-form-control" id="custom-end" name="endDate" type="date" required>
            </div>
            <div class="td-field">
              <label for="custom-transport">Transportation preference <span aria-hidden="true">*</span></label>
              <select class="td-form-control" id="custom-transport" name="transportation" required>
                <option value="">Choose a preference</option><option>Private car</option><option>Coach</option><option>Flight</option><option>Ferry</option><option>Flexible / please advise</option>
              </select>
            </div>
            <div class="td-field">
              <label for="custom-meal">Meal preference <span aria-hidden="true">*</span></label>
              <select class="td-form-control" id="custom-meal" name="meal" required>
                <option value="">Choose a preference</option><option>Local cuisine</option><option>Vegetarian</option><option>Halal</option><option>Vegan</option><option>No preference</option>
              </select>
            </div>
            <div class="td-field td-field-full">
              <label for="custom-hotel">Preferred hotel or accommodation <span aria-hidden="true">*</span></label>
              <input class="td-form-control" id="custom-hotel" name="hotel" type="text" maxlength="150" required placeholder="Enter your preferred accommodation">
              <p class="td-form-hint">The frontend does not contain a persisted hotel availability list, so availability must be confirmed by TIGO.</p>
            </div>
            <div class="td-field td-field-full">
              <label for="custom-special">Special requests</label>
              <textarea class="td-form-control" id="custom-special" name="specialRequests" placeholder="Accessibility needs, celebrations, accommodation preferences..." maxlength="1000"></textarea>
              <p class="td-form-hint">Share any important details to help shape your journey.</p>
            </div>
            <div class="td-field td-field-full">
              <label for="custom-description">Additional description</label>
              <textarea class="td-form-control" id="custom-description" name="description" placeholder="What would make this trip memorable for you?" maxlength="1500"></textarea>
            </div>
          </div>
          <div class="td-form-actions">
            <button class="td-button" type="submit">Submit Request</button>
            <button class="td-button td-button-secondary" type="reset">Clear Form</button>
          </div>
          <p class="td-form-feedback" role="status" aria-live="polite" data-custom-feedback></p>
        </form>
      </section>
    </div>
  </main>
  <div class="td-toast" role="status" aria-live="polite" data-customer-toast hidden></div>
</body>
</html>
