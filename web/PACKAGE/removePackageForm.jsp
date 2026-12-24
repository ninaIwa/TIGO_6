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
request.setAttribute("pageTitle", "Remove Package");
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <title>Remove Package | TIGO</title>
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
    <h1>Remove a <em>package.</em></h1>
    <p>Review the selected package before confirming its removal.</p>
  </div>
  <a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/packageHandler?action=list">Back to packages</a>
</header>

<section class="admin-panel admin-panel-pad" aria-labelledby="remove-package-heading">
  <c:if test="${not empty requestScope.packageError}">
    <p class="package-validation-message" role="alert"><c:out value="${requestScope.packageError}"/></p>
  </c:if>
  <div class="admin-section-heading">
    <div>
      <h2 id="remove-package-heading">Select package to remove</h2>
      <p>The package will be marked Removed and hidden from active listings. Historical booking references are preserved.</p>
    </div>
  </div>
  <c:if test="${not empty requestScope.selectedPackage}">
    <dl class="admin-detail-grid">
      <div><dt>Package</dt><dd><c:out value="${requestScope.selectedPackage.packageName}"/></dd></div>
      <div><dt>Location</dt><dd><c:out value="${requestScope.selectedPackage.tripLocation}"/></dd></div>
      <div><dt>Status</dt><dd><c:out value="${requestScope.selectedPackage.packageStatus}"/></dd></div>
    </dl>
  </c:if>
  <form action="${pageContext.request.contextPath}/packageHandler" method="post" onsubmit="return confirm('Mark the selected package as Removed? It will be hidden from active listings, while historical records are retained.');">
    <input type="hidden" name="action" value="remove">
    <div class="admin-form-grid">
      <div class="admin-field">
        <label for="package_id">Package <span aria-hidden="true">*</span></label>
        <select class="admin-form-control" id="package_id" name="package_id" required>
          <option value="">Select a package</option>
          <c:forEach items="${requestScope.packages}" var="pkg">
            <option value="<c:out value='${pkg.packageId}'/>" <c:if test="${param.package_id eq pkg.packageId}">selected</c:if>>
              <c:out value="${pkg.packageName}"/> — #<c:out value="${pkg.packageId}"/>
            </option>
          </c:forEach>
        </select>
        <small>Only active packages are available for removal.</small>
      </div>
    </div>
    <div class="package-step-actions">
      <a class="admin-button admin-button-secondary" href="${pageContext.request.contextPath}/packageHandler?action=list">Cancel</a>
      <button class="admin-button admin-button-danger" type="submit" <c:if test="${empty requestScope.packages}">disabled</c:if>>Remove Package</button>
    </div>
  </form>
</section>
</div>
</main>
</body>
</html>
