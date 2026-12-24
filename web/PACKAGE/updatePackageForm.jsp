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
request.setAttribute("pageTitle", "Update Package");
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <title>Update Package | TIGO</title>
  <script src="${pageContext.request.contextPath}/assets/js/script.js" defer></script>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/forms.css">
</head>
<body class="admin-dashboard">
<% if ("Admin".equals(packageRole)) { %>
<jsp:include page="/window/admin_window.jsp" />
<% } else { %>
<jsp:include page="/window/marketer_window.jsp" />
<% } %>

<header class="admin-page-heading">
  <div>
    <p class="admin-eyebrow">Package management</p>
    <h1>Update <em>details.</em></h1>
    <p>Select a package to load its current details, then save the changes.</p>
  </div>
  <a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/packageHandler?action=list">Back to packages</a>
</header>

<section class="admin-panel admin-panel-pad" aria-labelledby="select-package-heading">
  <c:if test="${not empty requestScope.packageError}">
    <p class="package-validation-message" role="alert"><c:out value="${requestScope.packageError}"/></p>
  </c:if>
  <div class="admin-section-heading">
    <div><h2 id="select-package-heading">Select a package</h2><p>Choose an active package to load its current details.</p></div>
  </div>
  <form class="admin-form-grid" action="${pageContext.request.contextPath}/packageHandler" method="get">
    <input type="hidden" name="action" value="loadUpdate">
    <div class="admin-field">
      <label for="package_id_select">Package <span aria-hidden="true">*</span></label>
      <select class="admin-form-control" id="package_id_select" name="package_id" required>
        <option value="">Select a package</option>
        <c:forEach items="${requestScope.packages}" var="pkg">
          <option value="<c:out value='${pkg.packageId}'/>" <c:if test="${param.package_id eq pkg.packageId}">selected</c:if>>
            <c:out value="${pkg.packageName}"/> — #<c:out value="${pkg.packageId}"/>
          </option>
        </c:forEach>
      </select>
    </div>
    <div class="admin-field">
      <span class="package-field-label">Load selected details</span>
      <button class="admin-button admin-button-secondary" type="submit">Load Package</button>
    </div>
  </form>
</section>

<section class="admin-panel admin-panel-pad" aria-labelledby="edit-package-heading">
  <div class="admin-section-heading">
    <div>
      <h2 id="edit-package-heading">Package details</h2>
      <p>Only authorized Admin and Marketer sessions can submit package changes.</p>
    </div>
  </div>
  <c:if test="${not empty requestScope.packageError}">
    <p class="package-validation-message" role="alert"><c:out value="${requestScope.packageError}"/></p>
  </c:if>
  <form id="package-edit-form" action="${pageContext.request.contextPath}/packageHandler" method="post">
    <input type="hidden" name="action" value="update">
    <input type="hidden" name="package_id" value="<c:out value='${param.package_id ne null ? param.package_id : requestScope.selectedPackage.packageId}'/>">
    <div class="admin-form-grid">
      <div class="admin-field">
        <label for="package_name">Package name <span aria-hidden="true">*</span></label>
        <input class="admin-form-control" id="package_name" name="package_name" type="text" maxlength="150" value="<c:out value='${param.package_name ne null ? param.package_name : requestScope.selectedPackage.packageName}'/>" required>
      </div>
      <div class="admin-field">
        <label for="package_type">Package type <span aria-hidden="true">*</span></label>
        <select class="admin-form-control" id="package_type" name="package_type" required>
          <option value="standard" <c:if test="${param.package_type eq 'standard' or (param.package_type eq null and requestScope.selectedPackage.packageType eq 'standard')}">selected</c:if>>Standard</option>
          <option value="custom" <c:if test="${param.package_type eq 'custom' or (param.package_type eq null and requestScope.selectedPackage.packageType eq 'custom')}">selected</c:if>>Custom</option>
        </select>
      </div>
      <div class="admin-field admin-field-full">
        <label for="trip_location">Trip location <span aria-hidden="true">*</span></label>
        <input class="admin-form-control" id="trip_location" name="trip_location" type="text" maxlength="150" value="<c:out value='${param.trip_location ne null ? param.trip_location : requestScope.selectedPackage.tripLocation}'/>" required>
      </div>
      <div class="admin-field admin-field-full">
        <label for="description">Description <span aria-hidden="true">*</span></label>
        <textarea class="admin-form-control" id="description" name="description" rows="5" required><c:out value="${param.description ne null ? param.description : requestScope.selectedPackage.description}"/></textarea>
      </div>
      <div class="admin-field">
        <label for="availability_start">Availability start <span aria-hidden="true">*</span></label>
        <input class="admin-form-control" id="availability_start" name="availability_start" type="date" value="<c:out value='${param.availability_start ne null ? param.availability_start : requestScope.selectedPackage.availabilityStart}'/>" required>
      </div>
      <div class="admin-field">
        <label for="availability_end">Availability end <span aria-hidden="true">*</span></label>
        <input class="admin-form-control" id="availability_end" name="availability_end" type="date" value="<c:out value='${param.availability_end ne null ? param.availability_end : requestScope.selectedPackage.availabilityEnd}'/>" required>
      </div>
      <div class="admin-field">
        <label for="duration_days">Duration (days) <span aria-hidden="true">*</span></label>
        <input class="admin-form-control" id="duration_days" name="duration_days" type="number" min="1" step="1" value="<c:out value='${param.duration_days ne null ? param.duration_days : requestScope.selectedPackage.durationDays}'/>" required>
      </div>
      <div class="admin-field">
        <label for="duration_nights">Duration (nights) <span aria-hidden="true">*</span></label>
        <input class="admin-form-control" id="duration_nights" name="duration_nights" type="number" min="0" step="1" value="<c:out value='${param.duration_nights ne null ? param.duration_nights : requestScope.selectedPackage.durationNights}'/>" required>
      </div>
      <div class="admin-field">
        <label for="price_per_pax">Price per pax (RM)</label>
        <input class="admin-form-control" id="price_per_pax" name="price_per_pax" type="number" min="0.01" step="0.01" value="<c:out value='${param.price_per_pax ne null ? param.price_per_pax : requestScope.selectedPackage.pricePerPax}'/>">
        <small>Required for Standard packages; optional for Custom packages.</small>
      </div>
      <div class="admin-field">
        <label for="capacity">Pax capacity</label>
        <input class="admin-form-control" id="capacity" name="capacity" type="number" min="1" step="1" value="<c:out value='${param.capacity ne null ? param.capacity : requestScope.selectedPackage.capacity}'/>">
        <small>Required for Standard packages; optional for Custom packages.</small>
      </div>
      <div class="admin-field">
        <label for="meal_option">Meal option</label>
        <select class="admin-form-control" id="meal_option" name="meal_option">
          <option value="">Select a meal option</option>
          <option value="Breakfast" <c:if test="${param.meal_option eq 'Breakfast' or (param.meal_option eq null and requestScope.selectedPackage.mealOption eq 'Breakfast')}">selected</c:if>>Breakfast</option>
          <option value="Lunch" <c:if test="${param.meal_option eq 'Lunch' or (param.meal_option eq null and requestScope.selectedPackage.mealOption eq 'Lunch')}">selected</c:if>>Lunch</option>
          <option value="Dinner" <c:if test="${param.meal_option eq 'Dinner' or (param.meal_option eq null and requestScope.selectedPackage.mealOption eq 'Dinner')}">selected</c:if>>Dinner</option>
          <option value="All Meals" <c:if test="${param.meal_option eq 'All Meals' or (param.meal_option eq null and requestScope.selectedPackage.mealOption eq 'All Meals')}">selected</c:if>>All Meals</option>
          <option value="No Meals" <c:if test="${param.meal_option eq 'No Meals' or (param.meal_option eq null and requestScope.selectedPackage.mealOption eq 'No Meals')}">selected</c:if>>No Meals</option>
        </select>
        <small>Required for Standard packages; optional for Custom packages.</small>
      </div>
      <div class="admin-field">
        <label for="package_status">Package status <span aria-hidden="true">*</span></label>
        <select class="admin-form-control" id="package_status" name="package_status" required>
          <option value="Draft" <c:if test="${param.package_status eq 'Draft' or (param.package_status eq null and requestScope.selectedPackage.packageStatus eq 'Draft')}">selected</c:if>>Draft</option>
          <option value="Live" <c:if test="${param.package_status eq 'Live' or (param.package_status eq null and requestScope.selectedPackage.packageStatus eq 'Live')}">selected</c:if>>Live</option>
        </select>
      </div>
      <div class="admin-field admin-field-full">
        <label for="image_url">Image URL <span aria-hidden="true">(optional)</span></label>
        <input class="admin-form-control" id="image_url" name="image_url" type="url" maxlength="500" value="<c:out value='${param.image_url ne null ? param.image_url : requestScope.selectedPackage.imageUrl}'/>">
      </div>
    </div>
    <div class="package-step-actions">
      <a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/packageHandler?action=list">Cancel</a>
      <button class="admin-button" type="submit" <c:if test="${empty requestScope.selectedPackage}">disabled</c:if>>Save Changes</button>
    </div>
  </form>
</section>
</div>
</main>
<script>
(function () {
  var type = document.getElementById("package_type");
  var price = document.getElementById("price_per_pax");
  var capacity = document.getElementById("capacity");
  var meals = document.getElementById("meal_option");
  var start = document.getElementById("availability_start");
  var end = document.getElementById("availability_end");

  function syncPackageRequirements() {
    var standard = type.value === "standard";
    price.required = standard;
    capacity.required = standard;
    meals.required = standard;
  }

  type.addEventListener("change", syncPackageRequirements);
  start.addEventListener("change", function () {
    end.min = start.value;
  });
  syncPackageRequirements();
  end.min = start.value;
}());
</script>
</body>
</html>
