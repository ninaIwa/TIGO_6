<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <meta name="description" content="Browse considered Malaysian journeys with TIGO Travel & Tours.">
  <title>Standard Booking | TIGO Travel &amp; Tours</title>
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
if (request.getAttribute("packageBrowseLoaded") == null) {
    response.sendRedirect(request.getContextPath()
            + "/packageHandler?action=browse");
    return;
}
boolean adminBookingRole = "Admin".equals(authRole);
String bookingPageClass = adminBookingRole
        ? "admin-dashboard" : "customer-dashboard";
request.setAttribute("pageTitle", "Standard Booking");
String bookingWindow = adminBookingRole
        ? "/window/admin_window.jsp" : "/window/customer_window.jsp";
%>
<body class="<%= bookingPageClass %>">
<%
request.getRequestDispatcher(bookingWindow).include(request, response);
%>

  

  
    
    
      <section class="td-hero" aria-labelledby="welcome-title">
        <div class="td-hero-copy">
          <p class="td-eyebrow">A considered escape awaits</p>
          <h1 id="welcome-title">Good morning, Aina.<br>Find your <em>horizon.</em></h1>
          <p>Thoughtful journeys, unforgettable places. Browse the available Malaysian escapes in our travel catalogue.</p>
        </div>
      </section>

      <section class="td-summary-grid" aria-label="Your travel summary">
        <article class="td-summary-card"><span>Active bookings</span><strong>2</strong></article>
        <article class="td-summary-card"><span>Total paid</span><strong>RM 7,460</strong></article>
      </section>

      <section aria-labelledby="packages-heading">
        <div class="td-section-heading">
          <div><h2 id="packages-heading">Journeys worth remembering</h2><p>Curated Malaysian escapes for your next chapter.</p></div>
          <label class="td-search-wrap"><span class="visually-hidden">Search packages by name, destination, or location</span><input class="td-search" type="search" placeholder="Search journeys..." data-package-search></label>
        </div>

        <div class="td-package-grid">
          <c:choose>
            <c:when test="${not empty requestScope.packageError}">
              <p class="td-empty-state" role="alert"><c:out value="${requestScope.packageError}"/></p>
            </c:when>
            <c:when test="${empty requestScope.packages}">
              <p class="td-empty-state" data-package-empty>No live travel packages are available right now.</p>
            </c:when>
            <c:otherwise>
              <c:forEach items="${requestScope.packages}" var="pkg">
                <article class="td-package-card" data-package-card
                         data-package-id="<c:out value='${pkg.packageId}'/>"
                         data-package-type="<c:out value='${pkg.packageType}'/>"
                         data-availability-start="<c:out value='${pkg.availabilityStart}'/>"
                         data-availability-end="<c:out value='${pkg.availabilityEnd}'/>"
                         data-duration-days="<c:out value='${pkg.durationDays}'/>"
                         data-nights="<c:out value='${pkg.durationNights}'/>"
                         data-capacity="<c:out value='${pkg.capacity}'/>"
                         data-booked-pax="0" data-min-pax="1"
                         data-package-name="<c:out value='${pkg.packageName}'/>"
                         data-destination="<c:out value='${pkg.tripLocation}'/>"
                         data-location="<c:out value='${pkg.tripLocation}'/>"
                         data-dates="<c:out value='${pkg.availabilityStart}'/> – <c:out value='${pkg.availabilityEnd}'/>"
                         data-duration="<c:out value='${pkg.durationDays}'/> days · <c:out value='${pkg.durationNights}'/> nights"
                         data-pax="<c:choose><c:when test='${not empty pkg.capacity}'><c:out value='${pkg.capacity}'/> travellers</c:when><c:otherwise>Flexible capacity</c:otherwise></c:choose>"
                         data-price="<c:choose><c:when test='${not empty pkg.pricePerPax}'>RM <c:out value='${pkg.pricePerPax}'/></c:when><c:otherwise>Request a quote</c:otherwise></c:choose>"
                         data-description="<c:out value='${pkg.description}'/>"
                         data-meal-option="<c:out value='${pkg.mealOption}'/>">
                  <div class="td-package-image">
                    <c:choose>
                      <c:when test="${not empty pkg.imageUrl}">
                        <img src="<c:out value='${pkg.imageUrl}'/>" alt="<c:out value='${pkg.packageName}'/> package image" loading="lazy">
                        <span class="td-image-tag"><c:out value="${pkg.tripLocation}"/></span>
                      </c:when>
                      <c:otherwise>
                        <span class="td-image-tag">Image unavailable · <c:out value="${pkg.tripLocation}"/></span>
                      </c:otherwise>
                    </c:choose>
                  </div>
                  <div class="td-package-body">
                    <p class="td-package-destination"><c:out value="${pkg.packageType}"/> package</p>
                    <h3><c:out value="${pkg.packageName}"/></h3>
                    <p class="td-package-description"><c:out value="${pkg.description}"/></p>
                    <div class="td-package-meta">
                      <div class="td-meta-item"><span>Availability</span><strong><c:out value="${pkg.availabilityStart}"/> – <c:out value="${pkg.availabilityEnd}"/></strong></div>
                      <div class="td-meta-item"><span>Duration</span><strong><c:out value="${pkg.durationDays}"/> days · <c:out value="${pkg.durationNights}"/> nights</strong></div>
                      <div class="td-meta-item"><span>Capacity</span><strong><c:choose><c:when test="${not empty pkg.capacity}"><c:out value="${pkg.capacity}"/> travellers</c:when><c:otherwise>Flexible</c:otherwise></c:choose></strong></div>
                      <div class="td-meta-item"><span>Meal option</span><strong><c:choose><c:when test="${not empty pkg.mealOption}"><c:out value="${pkg.mealOption}"/></c:when><c:otherwise>Not specified</c:otherwise></c:choose></strong></div>
                    </div>
                    <div class="td-package-footer">
                      <span class="td-price">
                        <c:choose>
                          <c:when test="${not empty pkg.pricePerPax}">Per pax<strong>RM <c:out value="${pkg.pricePerPax}"/></strong></c:when>
                          <c:otherwise><strong>Request a quote</strong></c:otherwise>
                        </c:choose>
                      </span>
                      <span class="td-card-actions">
                        <button class="td-button td-button-secondary" type="button" data-package-action="details">View Details</button>
                        <c:if test="${pkg.packageType eq 'standard' and not empty pkg.pricePerPax and not empty pkg.capacity}">
                          <button class="td-button" type="button" data-package-action="book">Book Now</button>
                        </c:if>
                      </span>
                    </div>
                  </div>
                </article>
              </c:forEach>
              <p class="td-empty-state" data-package-empty hidden>No journeys match your search. Try another destination.</p>
            </c:otherwise>
          </c:choose>
        </div>
      </section>
    </div>
  </main>

  <dialog class="td-dialog" data-package-dialog aria-labelledby="package-dialog-title">
    <div class="td-dialog-content">
      <div class="td-dialog-head"><h2 data-package-dialog-title id="package-dialog-title">Journey details</h2><button class="td-dialog-close" type="button" aria-label="Close dialog" data-package-dialog-close>×</button></div>
      <div class="td-dialog-body" data-package-dialog-body></div>
      <div class="td-dialog-foot"><button class="td-button" type="button" data-booking-preview-confirm>Close</button></div>
    </div>
  </dialog>
  <dialog class="td-dialog td-customer-booking-dialog" data-customer-booking-dialog aria-labelledby="customer-booking-title">
    <div class="td-dialog-content">
      <div class="td-dialog-head">
        <div><p class="td-booking-kicker">Your next escape</p><h2 id="customer-booking-title">Book this trip</h2></div>
        <button class="td-dialog-close" type="button" aria-label="Close booking form" data-customer-booking-close>×</button>
      </div>
      <form class="td-booking-form" method="post" action="${pageContext.request.contextPath}/bookingHandler" data-customer-booking-form data-server-submit="true">
        <input type="hidden" name="operation" value="standardBooking">
        <input type="hidden" name="packageId" value="">
        <fieldset data-booking-fields>
          <section class="td-booking-package-summary" aria-label="Selected package details">
            <div class="td-booking-summary-item td-booking-summary-name"><span>Selected package</span><strong data-booking-package-name></strong></div>
            <div class="td-booking-summary-item"><span>Location</span><strong data-booking-location></strong></div>
            <div class="td-booking-summary-item"><span>Travel duration</span><strong data-booking-duration></strong></div>
            <div class="td-booking-summary-item"><span>Nights</span><strong data-booking-nights></strong></div>
            <div class="td-booking-summary-item"><span>Remaining pax capacity</span><strong data-booking-capacity></strong></div>
          </section>
          <div class="td-booking-form-grid">
            <label class="td-booking-field">Preferred travel start date
              <input type="date" name="startDate" required data-booking-start>
            </label>
            <label class="td-booking-field">Preferred travel end date
              <input type="date" name="endDate" required data-booking-end>
            </label>
            <label class="td-booking-field">Pax
              <input type="number" name="pax" min="2" step="1" required data-booking-pax>
            </label>
          </div>
          <div class="td-booking-option-summary" aria-label="Package options">
            <div><span>Transportation</span><strong>Not specified</strong><small>RM 0 additional charge</small></div>
            <div><span>Meals option</span><strong>Not specified</strong><small>RM 0 additional charge</small></div>
            <div><span>Hotel option</span><strong>No hotel</strong><small>RM 0 surcharge</small></div>
          </div>
          <section class="td-booking-price-card" aria-live="polite" aria-label="Price breakdown">
            <h3 class="td-booking-price-title">Price breakdown</h3>
            <dl>
              <div><dt>Number of passengers</dt><dd data-price-pax>—</dd></div>
              <div><dt>Selected travel dates</dt><dd data-price-dates>—</dd></div>
              <div><dt>Package price per pax</dt><dd data-price-per-pax>—</dd></div>
              <div><dt>Transportation cost</dt><dd>RM 0</dd></div>
              <div><dt>Meals option</dt><dd>Not specified</dd></div>
              <div><dt>Hotel option and surcharge</dt><dd>No hotel · RM 0</dd></div>
              <div><dt>Original price</dt><dd data-price-original>—</dd></div>
              <div><dt>Booking-date discount</dt><dd>RM 0</dd></div>
              <div><dt>Seasonal discount</dt><dd data-price-seasonal>RM 0</dd></div>
              <div><dt>Permanent group discount</dt><dd data-price-group-discount>RM 0</dd></div>
              <div><dt>Total discount amount</dt><dd data-price-discount-total>RM 0</dd></div>
              <div class="td-booking-price-total"><dt>Final total price (RM)</dt><dd data-price-total>—</dd></div>
            </dl>
          </section>
          <label class="td-booking-field">Special requests (optional)
            <textarea name="specialRequests" maxlength="500" placeholder="Share any details we should know before your trip."></textarea>
          </label>
          <div class="td-booking-actions">
            <button class="td-button td-booking-confirm" type="submit">Confirm booking</button>
            <button class="td-button td-booking-cancel" type="button" data-customer-booking-close>Cancel</button>
          </div>
        </fieldset>
        <p class="td-booking-feedback" data-booking-feedback role="status" aria-live="polite" hidden></p>
        <a class="td-booking-my-bookings" href="${pageContext.request.contextPath}/BOOKING/viewBookingForm.jsp" data-booking-my-bookings hidden>View My Bookings</a>
      </form>
      <div class="td-dialog-foot"><button class="td-button" type="button" data-customer-booking-close>Close</button></div>
    </div>
  </dialog>
  <div class="td-toast" role="status" aria-live="polite" data-customer-toast hidden></div>
</body>
</html>
