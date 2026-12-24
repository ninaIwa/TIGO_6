<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Packages | TIGO Admin</title><link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin><script src="${pageContext.request.contextPath}/assets/js/script.js" defer></script><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/forms.css">
</head>
<body class="admin-dashboard">
<% request.setAttribute("pageTitle", "Packages"); %>
<jsp:include page="/window/admin_window.jsp" />


<header class="admin-page-heading"><div><p class="admin-eyebrow">Package management</p><h1>Curated <em>journeys.</em></h1><p>Manage standard and custom travel offerings and their essential trip information.</p></div><button class="admin-button" data-admin-dialog-open="package-form" data-dialog-title="Add Package">+ Add Package</button></header>
<section class="admin-summary-grid tigo-inline-96b58dc8fd"><article class="admin-summary-card"><span>Live packages</span><strong>12</strong><small>Across 8 destinations</small></article><article class="admin-summary-card"><span>Total bookings across packages</span><strong>284</strong><small>250 confirmed bookings</small></article></section>
<section class="admin-panel"><div class="admin-panel-pad"><div class="admin-toolbar"><div class="admin-search"><input type="search" placeholder="Search package or location" data-admin-search="data-admin-row"></div><span class="tigo-inline-17acd6c40c">12 packages</span></div></div><div class="admin-table-wrap"><table class="admin-table"><thead><tr><th>Package name</th><th>Type</th><th>Location</th><th>Price</th><th>Duration</th><th>Pax capacity</th><th>Availability</th><th>Actions</th></tr></thead><tbody><tr data-admin-row><td><strong>Island of Legends</strong></td><td>Standard</td><td>Langkawi, Kedah</td><td>RM 1,280</td><td>4D / 3N</td><td>20 pax</td><td><span class="admin-status" data-status="Live">Live</span></td><td><div class="admin-row-actions"><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="package-details" data-dialog-title="Island of Legends">Details</button><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="package-form" data-dialog-title="Edit Package">Edit</button><button class="admin-button admin-button-small admin-button-danger" data-admin-delete="Island of Legends">Delete</button></div></td></tr><tr data-admin-row><td><strong>Edge of the Wild</strong></td><td>Standard</td><td>Kota Kinabalu, Sabah</td><td>RM 2,450</td><td>5D / 4N</td><td>16 pax</td><td><span class="admin-status" data-status="Live">Live</span></td><td><div class="admin-row-actions"><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="package-details" data-dialog-title="Edge of the Wild">Details</button><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="package-form" data-dialog-title="Edit Package">Edit</button><button class="admin-button admin-button-small admin-button-danger" data-admin-delete="Edge of the Wild">Delete</button></div></td></tr><tr data-admin-row><td><strong>Tailored Highlands Escape</strong></td><td>Custom</td><td>Cameron Highlands</td><td>From RM 890</td><td>Flexible</td><td>Negotiable</td><td><span class="admin-status" data-status="Draft">Draft</span></td><td><div class="admin-row-actions"><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="package-details" data-dialog-title="Tailored Highlands Escape">Details</button><button class="admin-button admin-button-small admin-button-secondary" data-admin-dialog-open="package-form" data-dialog-title="Edit Package">Edit</button><button class="admin-button admin-button-small admin-button-danger" data-admin-delete="Tailored Highlands Escape">Delete</button></div></td></tr></tbody></table></div></section></div></main>
<dialog class="admin-dialog" id="package-form" aria-labelledby="package-form-title">
  <form id="package-admin-form" data-package-form method="dialog" novalidate>
    <div class="admin-dialog-head">
      <div>
        <p class="admin-eyebrow">PACKAGE BUILDER</p>
        <h2 id="package-form-title" data-admin-dialog-title>Add Package</h2>
      </div>
      <div class="package-step-indicator" aria-label="Package creation steps">
        <span data-package-step-indicator="1" aria-current="step">01 · Trip information</span>
        <span data-package-step-indicator="2">02 · Package details</span>
      </div>
      <button class="admin-dialog-close" type="button" data-admin-dialog-close aria-label="Close package form">×</button>
    </div>
    <div class="admin-dialog-body">
      <section data-package-step-panel="1" aria-labelledby="package-trip-heading">
        <fieldset class="package-section">
          <legend id="package-trip-heading">Basic trip information</legend>
          <div class="admin-form-grid">
            <div class="admin-field package-field">
              <label for="package-name">Package name <span aria-hidden="true">*</span></label>
              <input class="admin-form-control" id="package-name" name="packageName" type="text" autocomplete="off" required>
            </div>
            <div class="admin-field package-field">
              <label for="package-location">Trip location <span aria-hidden="true">*</span></label>
              <input class="admin-form-control" id="package-location" name="tripLocation" type="text" autocomplete="off" required>
            </div>
            <div class="admin-field package-field">
              <label for="package-availability-start">Availability start date <span aria-hidden="true">*</span></label>
              <input class="admin-form-control" id="package-availability-start" name="availabilityStart" type="date" required data-package-start-date>
            </div>
            <div class="admin-field package-field">
              <label for="package-availability-end">Availability end date <span aria-hidden="true">*</span></label>
              <input class="admin-form-control" id="package-availability-end" name="availabilityEnd" type="date" required data-package-end-date>
            </div>
            <div class="admin-field package-field admin-field-full">
              <label for="package-description">Package description <span aria-hidden="true">*</span></label>
              <textarea class="admin-form-control" id="package-description" name="packageDescription" rows="4" required></textarea>
            </div>
            <div class="admin-field package-field">
              <label for="package-image">Package image <span class="tigo-inline-4a5a188b34">(optional)</span></label>
              <input class="admin-form-control" id="package-image" name="packageImage" type="file" accept="image/*">
              <span class="package-field-hint">Image selection is a frontend preview only.</span>
            </div>
            <div class="admin-field package-field">
              <label for="package-duration-days">Travel duration (days) <span aria-hidden="true">*</span></label>
              <input class="admin-form-control" id="package-duration-days" name="durationDays" type="number" min="1" step="1" required data-package-duration>
            </div>
            <div class="admin-field package-field">
              <label for="package-duration-nights">Nights <span aria-hidden="true">*</span></label>
              <input class="admin-form-control" id="package-duration-nights" name="durationNights" type="number" min="0" step="1" value="0" required readonly data-package-nights>
              <label class="package-inline-check"><input type="checkbox" data-package-manual-nights> Set nights manually</label>
            </div>
          </div>
        </fieldset>

        <fieldset class="package-section">
          <legend>Daily activities</legend>
          <div class="package-section-heading">
            <div>
              <h3>Build the trip itinerary</h3>
              <p>Each day needs exactly three activity names. Add or remove rows as needed; the count must be exactly three before continuing.</p>
            </div>
            <button class="admin-button admin-button-secondary admin-button-small" type="button" data-package-add-day-activity>Add activity</button>
          </div>
          <div class="package-activity-tabs" role="tablist" aria-label="Trip days" data-package-day-tabs></div>
          <div data-package-day-panels>
            <p class="package-activity-empty">Enter a travel duration to create day tabs and activities.</p>
          </div>
          <p class="package-validation-message" role="alert" data-package-activity-error hidden></p>
        </fieldset>

        <fieldset class="package-section">
          <legend>Choose booking type</legend>
          <div class="package-type-options">
            <label class="package-type-option">
              <input type="radio" name="packageType" value="standard" required checked data-package-type>
              <span><strong>Standard Package</strong><small>One fixed price, one transport option, and an optional hotel.</small></span>
            </label>
            <label class="package-type-option">
              <input type="radio" name="packageType" value="custom" required data-package-type>
              <span><strong>Custom Trip Package</strong><small>Configure three transport and three hotel options for customers to choose from.</small></span>
            </label>
          </div>
        </fieldset>
        <div class="package-step-actions">
          <button class="admin-button" type="button" data-package-next>Continue to package details</button>
        </div>
      </section>

      <section data-package-step-panel="2" aria-labelledby="package-details-heading" hidden>
        <div class="package-section-heading">
          <div>
            <h3 id="package-details-heading">Package details</h3>
            <p>Complete the fields for the selected booking type.</p>
          </div>
        </div>

        <div data-package-details="standard">
          <fieldset class="package-section">
            <legend>Package information</legend>
            <div class="admin-form-grid">
              <div class="admin-field package-field">
                <label for="standard-price">Price (RM) per pax <span aria-hidden="true">*</span></label>
                <input class="admin-form-control" id="standard-price" name="standardPrice" type="number" min="0.01" step="0.01" required>
              </div>
              <div class="admin-field package-field">
                <label for="standard-capacity">Pax capacity <span aria-hidden="true">*</span></label>
                <input class="admin-form-control" id="standard-capacity" name="standardCapacity" type="number" min="1" step="1" required>
              </div>
            </div>
          </fieldset>
          <fieldset class="package-section">
            <legend>Transportation</legend>
            <div class="admin-form-grid">
              <div class="admin-field package-field">
                <label for="standard-transport-name">Transport name or type <span aria-hidden="true">*</span></label>
                <input class="admin-form-control" id="standard-transport-name" name="standardTransportName" type="text" required>
              </div>
              <div class="admin-field package-field">
                <label for="standard-transport-surcharge">Transport surcharge per pax (RM) <span aria-hidden="true">*</span></label>
                <input class="admin-form-control" id="standard-transport-surcharge" name="standardTransportSurcharge" type="number" min="0" step="0.01" required>
              </div>
            </div>
          </fieldset>
          <fieldset class="package-section">
            <legend>Hotel / accommodation</legend>
            <div class="admin-field package-field">
              <label for="standard-hotel-choice">Hotel option <span aria-hidden="true">*</span></label>
              <select class="admin-form-control" id="standard-hotel-choice" name="standardHotelChoice" required data-package-hotel-choice>
                <option value="">Choose an option</option>
                <option value="include">Include a hotel</option>
                <option value="none">No hotel</option>
              </select>
            </div>
            <div class="admin-form-grid package-hotel-fields" data-package-standard-hotel-fields hidden>
              <div class="admin-field package-field">
                <label for="standard-hotel-name">Hotel name <span aria-hidden="true">*</span></label>
                <input class="admin-form-control" id="standard-hotel-name" name="standardHotelName" type="text" required>
              </div>
              <div class="admin-field package-field">
                <label for="standard-hotel-rating">Hotel rating <span aria-hidden="true">*</span></label>
                <select class="admin-form-control" id="standard-hotel-rating" name="standardHotelRating" required>
                  <option value="">Choose a rating</option><option value="1">1 star</option><option value="2">2 stars</option><option value="3">3 stars</option><option value="4">4 stars</option><option value="5">5 stars</option>
                </select>
              </div>
              <div class="admin-field package-field admin-field-full">
                <label for="standard-hotel-description">Hotel description <span class="tigo-inline-4a5a188b34">(optional)</span></label>
                <textarea class="admin-form-control" id="standard-hotel-description" name="standardHotelDescription" rows="3"></textarea>
              </div>
              <div class="admin-field package-field">
                <label for="standard-hotel-surcharge">Hotel surcharge per pax (RM) <span aria-hidden="true">*</span></label>
                <input class="admin-form-control" id="standard-hotel-surcharge" name="standardHotelSurcharge" type="number" min="0" step="0.01" required>
              </div>
            </div>
          </fieldset>
          <fieldset class="package-section">
            <legend>Meals</legend>
            <div class="admin-field package-field">
              <label for="standard-meals">Meals option <span aria-hidden="true">*</span></label>
              <select class="admin-form-control" id="standard-meals" name="standardMeals" required>
                <option value="">Choose a meals option</option><option>Breakfast</option><option>Lunch</option><option>Dinner</option><option>All Meals</option><option>No Meals</option>
              </select>
            </div>
          </fieldset>
        </div>

        <div data-package-details="custom" hidden>
          <fieldset class="package-section">
            <legend>Transportation options</legend>
            <div class="package-section-heading"><div><h3>Three customer choices</h3><p>Enter all three options. The customer will choose one during booking; customers cannot create or edit these options.</p></div></div>
            <div class="package-option-grid">
              <section class="package-option-card" aria-labelledby="custom-transport-heading-1">
                <h4 id="custom-transport-heading-1">Transport option 1</h4>
                <div class="admin-field package-field"><label for="custom-transport-name-1">Transport name or type *</label><input class="admin-form-control" id="custom-transport-name-1" name="customTransportName1" type="text" required></div>
                <div class="admin-field package-field"><label for="custom-transport-description-1">Description *</label><textarea class="admin-form-control" id="custom-transport-description-1" name="customTransportDescription1" rows="2" required></textarea></div>
                <div class="admin-field package-field"><label for="custom-transport-surcharge-1">Surcharge per pax (RM) *</label><input class="admin-form-control" id="custom-transport-surcharge-1" name="customTransportSurcharge1" type="number" min="0" step="0.01" required></div>
              </section>
              <section class="package-option-card" aria-labelledby="custom-transport-heading-2">
                <h4 id="custom-transport-heading-2">Transport option 2</h4>
                <div class="admin-field package-field"><label for="custom-transport-name-2">Transport name or type *</label><input class="admin-form-control" id="custom-transport-name-2" name="customTransportName2" type="text" required></div>
                <div class="admin-field package-field"><label for="custom-transport-description-2">Description *</label><textarea class="admin-form-control" id="custom-transport-description-2" name="customTransportDescription2" rows="2" required></textarea></div>
                <div class="admin-field package-field"><label for="custom-transport-surcharge-2">Surcharge per pax (RM) *</label><input class="admin-form-control" id="custom-transport-surcharge-2" name="customTransportSurcharge2" type="number" min="0" step="0.01" required></div>
              </section>
              <section class="package-option-card" aria-labelledby="custom-transport-heading-3">
                <h4 id="custom-transport-heading-3">Transport option 3</h4>
                <div class="admin-field package-field"><label for="custom-transport-name-3">Transport name or type *</label><input class="admin-form-control" id="custom-transport-name-3" name="customTransportName3" type="text" required></div>
                <div class="admin-field package-field"><label for="custom-transport-description-3">Description *</label><textarea class="admin-form-control" id="custom-transport-description-3" name="customTransportDescription3" rows="2" required></textarea></div>
                <div class="admin-field package-field"><label for="custom-transport-surcharge-3">Surcharge per pax (RM) *</label><input class="admin-form-control" id="custom-transport-surcharge-3" name="customTransportSurcharge3" type="number" min="0" step="0.01" required></div>
              </section>
            </div>
          </fieldset>
          <fieldset class="package-section">
            <legend>Hotel options</legend>
            <div class="package-section-heading"><div><h3>Three customer choices</h3><p>Complete all three options. The customer will choose one during booking.</p></div></div>
            <div class="package-option-grid">
              <section class="package-option-card" aria-labelledby="custom-hotel-heading-1">
                <h4 id="custom-hotel-heading-1">Hotel option 1</h4>
                <div class="admin-field package-field"><label for="custom-hotel-name-1">Hotel name *</label><input class="admin-form-control" id="custom-hotel-name-1" name="customHotelName1" type="text" required></div>
                <div class="admin-field package-field"><label for="custom-hotel-rating-1">Hotel rating *</label><select class="admin-form-control" id="custom-hotel-rating-1" name="customHotelRating1" required><option value="">Choose a rating</option><option value="1">1 star</option><option value="2">2 stars</option><option value="3">3 stars</option><option value="4">4 stars</option><option value="5">5 stars</option></select></div>
                <div class="admin-field package-field"><label for="custom-hotel-description-1">Description *</label><textarea class="admin-form-control" id="custom-hotel-description-1" name="customHotelDescription1" rows="2" required></textarea></div>
                <div class="admin-field package-field"><label for="custom-hotel-surcharge-1">Surcharge per pax (RM) *</label><input class="admin-form-control" id="custom-hotel-surcharge-1" name="customHotelSurcharge1" type="number" min="0" step="0.01" required></div>
              </section>
              <section class="package-option-card" aria-labelledby="custom-hotel-heading-2">
                <h4 id="custom-hotel-heading-2">Hotel option 2</h4>
                <div class="admin-field package-field"><label for="custom-hotel-name-2">Hotel name *</label><input class="admin-form-control" id="custom-hotel-name-2" name="customHotelName2" type="text" required></div>
                <div class="admin-field package-field"><label for="custom-hotel-rating-2">Hotel rating *</label><select class="admin-form-control" id="custom-hotel-rating-2" name="customHotelRating2" required><option value="">Choose a rating</option><option value="1">1 star</option><option value="2">2 stars</option><option value="3">3 stars</option><option value="4">4 stars</option><option value="5">5 stars</option></select></div>
                <div class="admin-field package-field"><label for="custom-hotel-description-2">Description *</label><textarea class="admin-form-control" id="custom-hotel-description-2" name="customHotelDescription2" rows="2" required></textarea></div>
                <div class="admin-field package-field"><label for="custom-hotel-surcharge-2">Surcharge per pax (RM) *</label><input class="admin-form-control" id="custom-hotel-surcharge-2" name="customHotelSurcharge2" type="number" min="0" step="0.01" required></div>
              </section>
              <section class="package-option-card" aria-labelledby="custom-hotel-heading-3">
                <h4 id="custom-hotel-heading-3">Hotel option 3</h4>
                <div class="admin-field package-field"><label for="custom-hotel-name-3">Hotel name *</label><input class="admin-form-control" id="custom-hotel-name-3" name="customHotelName3" type="text" required></div>
                <div class="admin-field package-field"><label for="custom-hotel-rating-3">Hotel rating *</label><select class="admin-form-control" id="custom-hotel-rating-3" name="customHotelRating3" required><option value="">Choose a rating</option><option value="1">1 star</option><option value="2">2 stars</option><option value="3">3 stars</option><option value="4">4 stars</option><option value="5">5 stars</option></select></div>
                <div class="admin-field package-field"><label for="custom-hotel-description-3">Description *</label><textarea class="admin-form-control" id="custom-hotel-description-3" name="customHotelDescription3" rows="2" required></textarea></div>
                <div class="admin-field package-field"><label for="custom-hotel-surcharge-3">Surcharge per pax (RM) *</label><input class="admin-form-control" id="custom-hotel-surcharge-3" name="customHotelSurcharge3" type="number" min="0" step="0.01" required></div>
              </section>
            </div>
          </fieldset>
        </div>

        <p class="package-validation-message" role="alert" data-package-step2-error hidden></p>
        <div class="package-save-feedback" role="status" aria-live="polite" data-package-save-success hidden>
          <span data-package-save-copy></span>
          <div class="package-save-feedback-actions">
            <button class="admin-button admin-button-secondary admin-button-small" type="button" data-package-create-custom hidden>Create Custom Version</button>
            <button class="admin-button admin-button-small" type="button" data-package-finish>Finish</button>
          </div>
        </div>
      </section>
    </div>
    <div class="admin-dialog-foot package-step-actions package-step-actions-between" data-package-step-footer="2" hidden>
      <button class="admin-button admin-button-secondary" type="button" data-package-back>Back</button>
      <span>
        <button class="admin-button admin-button-secondary" type="button" data-admin-dialog-close>Cancel</button>
        <button class="admin-button" type="submit" data-package-save>Save Package</button>
      </span>
    </div>
  </form>
</dialog>
<dialog class="admin-dialog" id="package-details"><div class="admin-dialog-head"><h2 data-admin-dialog-title>Package Details</h2><button class="admin-dialog-close" data-admin-dialog-close>×</button></div><div class="admin-dialog-body"><dl class="admin-detail-grid"><div><dt>Package type</dt><dd>Standard</dd></div><div><dt>Status</dt><dd>Live</dd></div><div><dt>Price</dt><dd>RM 1,280</dd></div><div><dt>Pax capacity</dt><dd>20 pax</dd></div><div><dt>Availability</dt><dd>12 Mar – 15 Mar 2027</dd></div><div><dt>Transportation</dt><dd>Ferry &amp; private van</dd></div><div><dt>Meals</dt><dd>Breakfast included</dd></div><div><dt>Duration</dt><dd>4 days / 3 nights</dd></div></dl><h3 class="tigo-inline-80a0842618">Daily itinerary</h3><p>Day 1 – Arrival, island orientation and sunset at Pantai Cenang.</p><p>Day 2 – Mahsuri Heritage Village and Tanjung Rhu.</p><p>Day 3 – Kilim Geoforest Park mangrove cruise.</p><p>Day 4 – Breakfast, check-out and ferry transfer.</p></div><div class="admin-dialog-foot"><button class="admin-button admin-button-secondary" data-admin-dialog-close>Close</button></div></dialog>
<div class="admin-toast" hidden data-admin-toast></div></body></html>
