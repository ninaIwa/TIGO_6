<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
String packageRole = (String) session.getAttribute("authRole");
if (packageRole == null) {
    response.sendRedirect(request.getContextPath() + "/LOGIN/LoginForm.jsp");
    return;
}
if (!"Admin".equals(packageRole) && !"Marketer".equals(packageRole)) {
    response.sendError(javax.servlet.http.HttpServletResponse.SC_FORBIDDEN);
    return;
}
request.setAttribute("pageTitle", "Packages");
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <title>Packages | TIGO</title>
  <script src="${pageContext.request.contextPath}/assets/js/script.js" defer></script>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body class="admin-dashboard">
<% if ("Admin".equals(packageRole)) { %>
<jsp:include page="/window/admin_window.jsp" />
<% } else { %>
<jsp:include page="/window/marketer_window.jsp" />
<% } %>
<jsp:include page="/window/customer_window.jsp" />
<% } %>

<header class="admin-page-heading">
  <div>
    <p class="admin-eyebrow">Package management</p>
    <h1>Curated <em>journeys.</em></h1>
    <p>Search package details, review availability and manage travel offerings.</p>
  </div>
  <a class="admin-button" href="${pageContext.request.contextPath}/PACKAGE/packageForm.jsp">+ Add Package</a>
</header>

<c:if test="${not empty requestScope.packageMessage}">
  <div class="admin-panel admin-panel-pad" role="status"><c:out value="${requestScope.packageMessage}"/></div>
</c:if>
<c:if test="${not empty requestScope.packageError}">
  <div class="admin-panel admin-panel-pad package-validation-message" role="alert"><c:out value="${requestScope.packageError}"/></div>
</c:if>
<c:if test="${not empty requestScope.selectedPackage}">
  <section class="admin-panel admin-panel-pad" aria-labelledby="package-details-heading">
    <div class="admin-section-heading">
      <div>
        <h2 id="package-details-heading"><c:out value="${requestScope.selectedPackage.packageName}"/></h2>
        <p>Package details · ID <c:out value="${requestScope.selectedPackage.packageId}"/></p>
      </div>
      <a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/packageHandler?action=list">Close details</a>
    </div>
    <dl class="admin-detail-grid">
      <div><dt>Type</dt><dd><c:out value="${requestScope.selectedPackage.packageType}"/></dd></div>
      <div><dt>Trip location</dt><dd><c:out value="${requestScope.selectedPackage.tripLocation}"/></dd></div>
      <div><dt>Description</dt><dd><c:out value="${requestScope.selectedPackage.description}"/></dd></div>
      <div><dt>Availability</dt><dd><c:out value="${requestScope.selectedPackage.availabilityStart}"/> – <c:out value="${requestScope.selectedPackage.availabilityEnd}"/></dd></div>
      <div><dt>Duration</dt><dd><c:out value="${requestScope.selectedPackage.durationDays}"/> days / <c:out value="${requestScope.selectedPackage.durationNights}"/> nights</dd></div>
      <div><dt>Price per pax</dt><dd><c:choose><c:when test="${not empty requestScope.selectedPackage.pricePerPax}">RM <c:out value="${requestScope.selectedPackage.pricePerPax}"/></c:when><c:otherwise>Custom quote</c:otherwise></c:choose></dd></div>
      <div><dt>Capacity</dt><dd><c:choose><c:when test="${not empty requestScope.selectedPackage.capacity}"><c:out value="${requestScope.selectedPackage.capacity}"/> pax</c:when><c:otherwise>Flexible</c:otherwise></c:choose></dd></div>
      <div><dt>Meal option</dt><dd><c:out value="${requestScope.selectedPackage.mealOption}"/></dd></div>
      <div><dt>Image URL</dt><dd><c:out value="${requestScope.selectedPackage.imageUrl}"/></dd></div>
      <div><dt>Status</dt><dd><c:out value="${requestScope.selectedPackage.packageStatus}"/></dd></div>
    </dl>
  </section>
</c:if>

<section class="admin-panel" aria-label="Package list">
  <div class="admin-panel-pad">
    <form class="admin-toolbar" action="${pageContext.request.contextPath}/packageHandler" method="get">
      <input type="hidden" name="action" value="list">
      <label class="admin-search">
        <span class="marketer-visually-hidden">Search packages by name or location</span>
        <input type="search" name="search" maxlength="150" value="<c:out value='${param.search}'/>" placeholder="Search package name or location">
      </label>
      <button class="admin-button admin-button-secondary" type="submit">Search</button>
      <span class="marketer-result-note">Packages</span>
    </form>
  </div>
  <div class="admin-table-wrap">
    <table class="admin-table">
      <thead>
        <tr>
          <th>Package ID</th>
          <th>Package name</th>
          <th>Type</th>
          <th>Trip location</th>
          <th>Availability</th>
          <th>Duration</th>
          <th>Price per pax</th>
          <th>Capacity</th>
          <th>Status</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <c:choose>
          <c:when test="${not empty requestScope.packages}">
            <c:forEach items="${requestScope.packages}" var="pkg">
              <tr>
                <td><c:out value="${pkg.packageId}"/></td>
                <td><strong><c:out value="${pkg.packageName}"/></strong></td>
                <td><c:out value="${pkg.packageType}"/></td>
                <td><c:out value="${pkg.tripLocation}"/></td>
                <td><c:out value="${pkg.availabilityStart}"/> – <c:out value="${pkg.availabilityEnd}"/></td>
                <td><c:out value="${pkg.durationDays}"/>D / <c:out value="${pkg.durationNights}"/>N</td>
                <td>
                  <c:choose>
                    <c:when test="${not empty pkg.pricePerPax}">RM <c:out value="${pkg.pricePerPax}"/></c:when>
                    <c:otherwise>Custom quote</c:otherwise>
                  </c:choose>
                </td>
                <td><c:choose><c:when test="${not empty pkg.capacity}"><c:out value="${pkg.capacity}"/> pax</c:when><c:otherwise>Flexible</c:otherwise></c:choose></td>
                <td><span class="admin-status" data-status="<c:out value='${pkg.packageStatus}'/>"><c:out value="${pkg.packageStatus}"/></span></td>
                <td>
                  <div class="admin-row-actions">
                    <a class="admin-button admin-button-small admin-button-secondary" href="${pageContext.request.contextPath}/packageHandler?action=view&amp;package_id=${pkg.packageId}">Details</a>
                    <a class="admin-button admin-button-small admin-button-secondary" href="${pageContext.request.contextPath}/packageHandler?action=loadUpdate&amp;package_id=${pkg.packageId}">Edit</a>
                    <a class="admin-button admin-button-small admin-button-danger" href="${pageContext.request.contextPath}/packageHandler?action=loadRemove&amp;package_id=${pkg.packageId}">Remove</a>
                  </div>
                </td>
              </tr>
            </c:forEach>
          </c:when>
          <c:otherwise>
            <c:choose>
              <c:when test="${not empty requestScope.packageError}">
                <tr><td colspan="10">Package records could not be loaded.</td></tr>
              </c:when>
              <c:otherwise>
                <tr><td colspan="10">No active package records match your search.</td></tr>
              </c:otherwise>
            </c:choose>
          </c:otherwise>
        </c:choose>
      </tbody>
    </table>
  </div>
</section>
</div>
</main>
</body>
</html>
