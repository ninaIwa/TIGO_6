/* 
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

const menuToggle = document.querySelector(".menu-toggle");
const navigationMenu = document.querySelector(".navigation-menu");

if (menuToggle && navigationMenu) {
  const setMenuOpen = (isOpen) => {
    menuToggle.setAttribute("aria-expanded", String(isOpen));
    menuToggle.setAttribute("aria-label", isOpen ? "Close navigation menu" : "Open navigation menu");
    navigationMenu.classList.toggle("is-open", isOpen);
    document.body.classList.toggle("menu-open", isOpen);
  };

  menuToggle.addEventListener("click", () => {
    setMenuOpen(menuToggle.getAttribute("aria-expanded") !== "true");
  });

  navigationMenu.addEventListener("click", (event) => {
    if (event.target.closest("a")) {
      setMenuOpen(false);
    }
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && menuToggle.getAttribute("aria-expanded") === "true") {
      setMenuOpen(false);
      menuToggle.focus();
    }
  });

  window.addEventListener("resize", () => {
    if (window.innerWidth > 700) {
      setMenuOpen(false);
    }
  });
}

document.querySelectorAll("[data-password-toggle]").forEach((toggle) => {
  toggle.addEventListener("click", () => {
    const input = toggle.parentElement.querySelector("[data-password-input]");
    const isVisible = input.type === "text";
    input.type = isVisible ? "password" : "text";
    toggle.setAttribute("aria-pressed", String(!isVisible));
    toggle.setAttribute("aria-label", isVisible ? "Show password" : "Hide password");
  });
});

const registerForm = document.querySelector("[data-register-form]");

if (registerForm) {
  const passwordInput = registerForm.querySelector("[data-strength-input]");
  const confirmInput = registerForm.querySelector("[data-confirm-password]");
  const meter = registerForm.querySelector("[data-strength-meter]");
  const strengthCopy = registerForm.querySelector("[data-strength-copy]");

  const updatePasswordMatch = () => {
    confirmInput.setCustomValidity(
      confirmInput.value && confirmInput.value !== passwordInput.value
        ? "Passwords do not match."
        : ""
    );
  };

  passwordInput.addEventListener("input", () => {
    const password = passwordInput.value;
    const score = [
      password.length >= 8,
      /[a-z]/.test(password) && /[A-Z]/.test(password),
      /\d/.test(password),
      /[^A-Za-z0-9]/.test(password)
    ].filter(Boolean).length;
    const labels = ["Password strength", "Weak password", "Fair password", "Good password", "Strong password"];
    meter.setAttribute("data-strength-level", String(score));
    strengthCopy.textContent = labels[score];
    updatePasswordMatch();
  });

  confirmInput.addEventListener("input", updatePasswordMatch);
  registerForm.addEventListener("submit", (event) => {
    updatePasswordMatch();
    if (!registerForm.reportValidity()) {
      event.preventDefault();
    }
  });
}

document.querySelectorAll("[data-demo-form]").forEach((form) => {
  form.addEventListener("submit", (event) => {
    event.preventDefault();
    if (!form.reportValidity()) {
      return;
    }

    const feedback = form.querySelector("[data-form-feedback]");
    const demoMessages = {
      login: "This frontend demo does not sign you in or access an account.",
      register: "Your details passed the demo checks. Account creation is not connected yet.",
      cancel: "Cancellation request passed the demo checks. No booking was changed."
    };
    const isRegistration = form.dataset.demoForm === "register";
    feedback.textContent = demoMessages[form.dataset.demoForm]
      || "This frontend demo does not send data to a server.";
    feedback.classList.add("is-visible");
    form.querySelectorAll('input[type="password"]').forEach((input) => {
      input.value = "";
    });
    if (isRegistration) {
      form.querySelectorAll('input:not([type="password"])').forEach((input) => {
        input.value = "";
      });
      form.querySelector("[data-strength-meter]").removeAttribute("data-strength-level");
      form.querySelector("[data-strength-copy]").textContent = "Password strength";
    }
  });
});

const customerToast = document.querySelector("[data-customer-toast]");
let customerToastTimer;

const showCustomerToast = (message) => {
  if (!customerToast) {
    return;
  }
  customerToast.textContent = message;
  customerToast.hidden = false;
  window.clearTimeout(customerToastTimer);
  customerToastTimer = window.setTimeout(() => {
    customerToast.hidden = true;
  }, 3600);
};

const customerBookingsStorageKey = "tigo.customerBookings.v1";

const isStoredCustomerBooking = (booking) =>
  booking &&
  typeof booking.id === "string" &&
  typeof booking.packageId === "string" &&
  typeof booking.packageName === "string" &&
  typeof booking.startDate === "string" &&
  typeof booking.endDate === "string" &&
  Number.isFinite(Number(booking.pax)) &&
  Number.isFinite(Number(booking.total)) &&
  typeof booking.status === "string";

const readCustomerBookings = () => {
  const saved = window.localStorage.getItem(customerBookingsStorageKey);
  if (!saved) {
    return [];
  }

  const bookings = JSON.parse(saved);
  if (!Array.isArray(bookings) || !bookings.every(isStoredCustomerBooking)) {
    throw new Error("Saved booking data has an unexpected format.");
  }
  return bookings;
};

const writeCustomerBookings = (bookings) => {
  window.localStorage.setItem(customerBookingsStorageKey, JSON.stringify(bookings));
};

const readCustomerBookingsForDisplay = () => {
  try {
    return readCustomerBookings();
  } catch (error) {
    console.error("Unable to read saved customer bookings.", error);
    showCustomerToast("Saved bookings could not be loaded from this browser.");
    return [];
  }
};

const formatCustomerRM = (amount) =>
  `RM ${Number(amount).toLocaleString("en-MY", { maximumFractionDigits: 2 })}`;

const formatCustomerDate = (dateValue, month = "short") =>
  new Date(`${dateValue}T00:00:00`).toLocaleDateString("en-MY", {
    day: "numeric",
    month,
    year: "numeric"
  });

const toLocalISODate = (date) =>
  `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, "0")}-${String(date.getDate()).padStart(2, "0")}`;

const getLocalTodayISO = () => toLocalISODate(new Date());

const addDaysToISODate = (dateValue, days) => {
  const date = new Date(`${dateValue}T00:00:00`);
  date.setDate(date.getDate() + days);
  return toLocalISODate(date);
};

document.querySelectorAll("[data-placeholder-link]").forEach((link) => {
  link.addEventListener("click", (event) => {
    event.preventDefault();
    showCustomerToast(`${link.textContent.trim()} is not part of this prototype yet.`);
  });
});

const packageSearch = document.querySelector("[data-package-search]");

if (packageSearch) {
  const packageCards = Array.from(document.querySelectorAll("[data-package-card]"));
  const emptyState = document.querySelector("[data-package-empty]");

  const filterPackages = () => {
    const query = packageSearch.value.trim().toLowerCase();
    let visibleCount = 0;

    packageCards.forEach((card) => {
      const searchableText = `${card.dataset.packageName} ${card.dataset.destination} ${card.dataset.location}`.toLowerCase();
      const isVisible = searchableText.includes(query);
      card.hidden = !isVisible;
      visibleCount += Number(isVisible);
    });

    if (emptyState) {
      emptyState.hidden = visibleCount > 0;
    }
  };

  packageSearch.addEventListener("input", filterPackages);
  filterPackages();

  const packageDialog = document.querySelector("[data-package-dialog]");
  const packageDialogTitle = document.querySelector("[data-package-dialog-title]");
  const packageDialogBody = document.querySelector("[data-package-dialog-body]");
  const bookingDialog = document.querySelector("[data-customer-booking-dialog]");
  const bookingForm = document.querySelector("[data-customer-booking-form]");
  const bookingFields = document.querySelector("[data-booking-fields]");
  const bookingFeedback = document.querySelector("[data-booking-feedback]");
  const bookingMyBookingsLink = document.querySelector("[data-booking-my-bookings]");
  const bookingStartInput = document.querySelector("[data-booking-start]");
  const bookingEndInput = document.querySelector("[data-booking-end]");
  const bookingPaxInput = document.querySelector("[data-booking-pax]");
  const bookingPackageIdInput = bookingForm?.querySelector('[name="packageId"]');
  let activePackage = null;
  let activeCapacity = 0;

  const getPackageInfo = (card) => {
    const priceMatch = card.dataset.price.match(/[\d,]+(?:\.\d{1,2})?/);
    const pricePerPax = priceMatch ? Number(priceMatch[0].replace(/,/g, "")) : NaN;
    const info = {
      id: card.dataset.packageId,
      name: card.dataset.packageName,
      destination: card.dataset.destination,
      location: card.dataset.location,
      description: card.dataset.description,
      availabilityStart: card.dataset.availabilityStart,
      availabilityEnd: card.dataset.availabilityEnd,
      durationDays: Number(card.dataset.durationDays),
      nights: Number(card.dataset.nights),
      capacity: Number(card.dataset.capacity),
      initiallyBooked: Number(card.dataset.bookedPax || 0),
      minimumPax: Number(card.dataset.minPax),
      pricePerPax
    };

    if (
      !info.id ||
      !info.name ||
      !info.availabilityStart ||
      !info.availabilityEnd ||
      !Number.isFinite(info.durationDays) ||
      !Number.isFinite(info.nights) ||
      !Number.isFinite(info.capacity) ||
      !Number.isFinite(info.pricePerPax)
    ) {
      throw new Error(`Package information is incomplete for ${info.name || "this trip"}.`);
    }
    return info;
  };

  const getRemainingCapacity = (packageInfo, bookings) => {
    const savedPax = bookings
      .filter((booking) =>
        booking.packageId === packageInfo.id &&
        booking.status !== "Cancelled" &&
        booking.status !== "Completed"
      )
      .reduce((total, booking) => total + Number(booking.pax), 0);
    return Math.max(0, packageInfo.capacity - packageInfo.initiallyBooked - savedPax);
  };

  const setBookingFeedback = (message, state = "success") => {
    bookingFeedback.textContent = message;
    bookingFeedback.dataset.state = state;
    bookingFeedback.hidden = false;
  };

  const getSeasonalDiscount = (packageInfo, pax, travelStart, travelEnd, originalPrice) => {
    const today = getLocalTodayISO();
    const description = `${packageInfo.name} ${packageInfo.destination} ${packageInfo.location} ${packageInfo.description}`.toLowerCase();
    const isCoastal = /\b(coast|coastal|island|sea|cove)\b/.test(description);
    const isHighland = /\b(highlands?|mountains?|cameron)\b/.test(description);
    const inBookingOfferPeriod = today >= "2026-11-01" && today <= "2026-12-20";
    const inHighlandTravelPeriod =
      travelStart >= "2027-02-01" &&
      travelEnd <= "2027-04-30";

    if (isCoastal && inBookingOfferPeriod) {
      return { name: "Moonlit Coast Escape", amount: Math.min(180, originalPrice) };
    }
    if (isHighland && inHighlandTravelPeriod) {
      return { name: "Highland Golden Hour", amount: originalPrice * 0.15 };
    }
    return { name: "", amount: 0 };
  };

  const updateBookingPrice = () => {
    if (!activePackage) {
      return;
    }

    const pax = Number(bookingPaxInput.value) || 0;
    const startDate = bookingStartInput.value;
    const endDate = bookingEndInput.value;
    const packageSubtotal = activePackage.pricePerPax * pax;
    const originalPrice = packageSubtotal;
    const seasonal = getSeasonalDiscount(activePackage, pax, startDate, endDate, originalPrice);
    const groupDiscount = seasonal.amount > 0
      ? 0
      : pax >= 25
        ? 50
        : pax >= 5
          ? 10
          : 0;
    const totalDiscount = seasonal.amount + groupDiscount;
    const finalPrice = Math.max(0, originalPrice - totalDiscount);

    document.querySelector("[data-price-pax]").textContent = pax ? String(pax) : "—";
    document.querySelector("[data-price-dates]").textContent = startDate && endDate
      ? `${formatCustomerDate(startDate)} – ${formatCustomerDate(endDate)}`
      : "Choose travel dates";
    document.querySelector("[data-price-per-pax]").textContent = formatCustomerRM(activePackage.pricePerPax);
    document.querySelector("[data-price-original]").textContent = formatCustomerRM(originalPrice);
    document.querySelector("[data-price-seasonal]").textContent = seasonal.amount
      ? `${formatCustomerRM(seasonal.amount)} · ${seasonal.name}`
      : "RM 0";
    document.querySelector("[data-price-group-discount]").textContent = formatCustomerRM(groupDiscount);
    document.querySelector("[data-price-discount-total]").textContent = formatCustomerRM(totalDiscount);
    document.querySelector("[data-price-total]").textContent = formatCustomerRM(finalPrice);
  };

  const updateBookingDateValidity = () => {
    if (!activePackage) {
      return;
    }
    const startDate = bookingStartInput.value;
    const endDate = bookingEndInput.value;
    bookingStartInput.setCustomValidity(
      startDate && (
        startDate < activePackage.availabilityStart ||
        startDate > activePackage.availabilityEnd
      )
        ? "Choose a start date within this package's availability period."
        : ""
    );
    bookingEndInput.setCustomValidity(
      endDate && (
        endDate < activePackage.availabilityStart ||
        endDate > activePackage.availabilityEnd ||
        (startDate && endDate < startDate)
      )
        ? "Choose an end date on or after the start date and within package availability."
        : ""
    );
    bookingPaxInput.setCustomValidity(
      Number(bookingPaxInput.value) > activeCapacity
        ? `Only ${activeCapacity} pax capacity remains for this package.`
        : ""
    );
  };

  document.querySelectorAll("[data-package-action]").forEach((button) => {
    button.addEventListener("click", () => {
      const card = button.closest("[data-package-card]");
      if (!card || !packageDialog) {
        return;
      }

      if (button.dataset.packageAction === "book") {
        let packageInfo;
        let bookings;
        try {
          packageInfo = getPackageInfo(card);
          bookings = bookingForm.dataset.serverSubmit === "true" ? [] : readCustomerBookings();
        } catch (error) {
          console.error("Unable to open the customer booking form.", error);
          showCustomerToast("Saved booking data could not be read, so capacity cannot be confirmed.");
          return;
        }
        activePackage = packageInfo;
        bookingPackageIdInput.value = packageInfo.id;
        activeCapacity = getRemainingCapacity(packageInfo, bookings);
        bookingForm.reset();
        bookingFields.disabled = false;
        bookingFeedback.hidden = true;
        bookingMyBookingsLink.hidden = true;
        bookingPaxInput.min = String(packageInfo.minimumPax);
        bookingPaxInput.max = String(activeCapacity);
        bookingPaxInput.value = String(Math.min(packageInfo.minimumPax, activeCapacity));
        bookingStartInput.min = packageInfo.availabilityStart;
        bookingStartInput.max = packageInfo.availabilityEnd;
        bookingEndInput.min = packageInfo.availabilityStart;
        bookingEndInput.max = packageInfo.availabilityEnd;
        document.querySelector("[data-booking-package-name]").textContent = packageInfo.name;
        document.querySelector("[data-booking-location]").textContent = `${packageInfo.destination} · ${packageInfo.location}`;
        document.querySelector("[data-booking-duration]").textContent = `${packageInfo.durationDays} days`;
        document.querySelector("[data-booking-nights]").textContent = `${packageInfo.nights} nights`;
        document.querySelector("[data-booking-capacity]").textContent =
          `${activeCapacity} of ${packageInfo.capacity} pax remaining`;
        updateBookingDateValidity();
        updateBookingPrice();
        bookingDialog.showModal();
        return;
      }

      packageDialogTitle.textContent = card.dataset.packageName;
      packageDialogBody.replaceChildren();
      const details = [
        card.dataset.description,
        `Destination: ${card.dataset.destination} (${card.dataset.location})`,
        `Travel dates: ${card.dataset.dates}`,
        `Duration: ${card.dataset.duration}`,
        `Capacity: ${card.dataset.pax}`,
        `Price: ${card.dataset.price}`
      ];

      details.forEach((text) => {
        const paragraph = document.createElement("p");
        paragraph.textContent = text;
        packageDialogBody.append(paragraph);
      });

      packageDialog.showModal();
    });
  });

  bookingStartInput.addEventListener("change", () => {
    if (activePackage && bookingStartInput.value) {
      bookingEndInput.min = bookingStartInput.value;
      bookingEndInput.max = activePackage.availabilityEnd;
      if (bookingEndInput.value && bookingEndInput.value < bookingStartInput.value) {
        bookingEndInput.value = "";
      }
    } else if (activePackage) {
      bookingEndInput.min = activePackage.availabilityStart;
      bookingEndInput.max = activePackage.availabilityEnd;
      bookingEndInput.value = "";
    }
    updateBookingDateValidity();
    updateBookingPrice();
  });

  [bookingEndInput, bookingPaxInput].forEach((input) => {
    input.addEventListener("input", () => {
      updateBookingDateValidity();
      updateBookingPrice();
    });
    input.addEventListener("change", () => {
      updateBookingDateValidity();
      updateBookingPrice();
    });
  });

  bookingForm.addEventListener("submit", (event) => {
    updateBookingDateValidity();
    if (!bookingForm.reportValidity()) {
      event.preventDefault();
      return;
    }
    if (bookingForm.dataset.serverSubmit === "true") {
      if (!activePackage) {
        event.preventDefault();
        showCustomerToast("Select a package before submitting the booking.");
      }
      return;
    }

    event.preventDefault();

    try {
      const bookings = readCustomerBookings();
      activeCapacity = getRemainingCapacity(activePackage, bookings);
      bookingPaxInput.max = String(activeCapacity);
      updateBookingDateValidity();
      if (Number(bookingPaxInput.value) > activeCapacity || activeCapacity < activePackage.minimumPax) {
        bookingPaxInput.setCustomValidity(`Only ${activeCapacity} pax capacity remains for this package.`);
        bookingPaxInput.reportValidity();
        document.querySelector("[data-booking-capacity]").textContent =
          `${activeCapacity} of ${activePackage.capacity} pax remaining`;
        return;
      }

      const pax = Number(bookingPaxInput.value);
      const originalPrice = activePackage.pricePerPax * pax;
      const seasonal = getSeasonalDiscount(
        activePackage,
        pax,
        bookingStartInput.value,
        bookingEndInput.value,
        originalPrice
      );
      const groupDiscount = seasonal.amount > 0
        ? 0
        : pax >= 25
          ? 50
          : pax >= 5
            ? 10
            : 0;
      const totalDiscount = seasonal.amount + groupDiscount;
      const total = Math.max(0, originalPrice - totalDiscount);
      const booking = {
        id: `TIGO-${Date.now()}`,
        packageId: activePackage.id,
        packageName: activePackage.name,
        destination: activePackage.destination,
        location: activePackage.location,
        startDate: bookingStartInput.value,
        endDate: bookingEndInput.value,
        durationDays: activePackage.durationDays,
        nights: activePackage.nights,
        pax,
        pricePerPax: activePackage.pricePerPax,
        transportation: "Not specified",
        transportationCost: 0,
        mealsOption: "Not specified",
        hotel: "No hotel",
        hotelSurcharge: 0,
        originalPrice,
        bookingDateDiscount: 0,
        seasonalDiscount: seasonal.amount,
        seasonalOfferName: seasonal.name,
        groupDiscount,
        totalDiscount,
        total,
        specialRequests: bookingForm.elements.specialRequests.value.trim(),
        status: "Confirmed",
        paymentStatus: "Awaiting Payment",
        amountPaid: 0,
        balance: total,
        createdAt: new Date().toISOString()
      };
      bookings.push(booking);
      writeCustomerBookings(bookings);

      setBookingFeedback(
        `Booking confirmed. Your booking ID is ${booking.id}. The total of ${formatCustomerRM(total)} is listed as awaiting payment in this frontend demo.`
      );
      bookingFields.disabled = true;
      bookingMyBookingsLink.hidden = false;
      showCustomerToast(`Booking ${booking.id} was saved in this browser.`);
    } catch (error) {
      console.error("Unable to save the customer booking.", error);
      setBookingFeedback(
        "This booking could not be saved in this browser. Check browser storage availability and try again.",
        "error"
      );
    }
  });

  document.querySelector("[data-package-dialog-close]")?.addEventListener("click", () => {
    packageDialog?.close();
  });

  document.querySelector("[data-booking-preview-confirm]")?.addEventListener("click", () => {
    packageDialog?.close();
  });

  document.querySelectorAll("[data-customer-booking-close]").forEach((button) => {
    button.addEventListener("click", () => bookingDialog.close());
  });
}

const customBookingForm = document.querySelector("[data-custom-booking-form]");

if (customBookingForm) {
  const startDate = customBookingForm.querySelector('[name="startDate"]');
  const endDate = customBookingForm.querySelector('[name="endDate"]');
  const feedback = customBookingForm.querySelector("[data-custom-feedback]");
  const today = new Date();
  const localToday = new Date(today.getTime() - today.getTimezoneOffset() * 60000)
    .toISOString()
    .slice(0, 10);

  startDate.min = localToday;
  endDate.min = localToday;

  startDate.addEventListener("change", () => {
    endDate.min = startDate.value || localToday;
    if (endDate.value && endDate.value < endDate.min) {
      endDate.value = "";
    }
  });

  customBookingForm.addEventListener("submit", (event) => {
    endDate.setCustomValidity(
      startDate.value && endDate.value && endDate.value <= startDate.value
        ? "Please choose an end date after the start date."
        : ""
    );

    if (!customBookingForm.reportValidity()) {
      event.preventDefault();
      return;
    }

    if (customBookingForm.dataset.serverSubmit === "true") {
      return;
    }

    event.preventDefault();
    const destination = customBookingForm.elements.destination.value.trim();
    feedback.textContent = `Your custom trip request for ${destination} is ready. This frontend prototype does not submit or save requests yet.`;
    feedback.classList.add("is-visible");
  });

  customBookingForm.addEventListener("reset", () => {
    window.setTimeout(() => {
      endDate.setCustomValidity("");
      endDate.min = localToday;
      feedback.textContent = "";
      feedback.classList.remove("is-visible");
    }, 0);
  });
}

const bookingsBody = document.querySelector("[data-bookings-body]");

if (bookingsBody) {
  readCustomerBookingsForDisplay().forEach((booking) => {
    const row = document.createElement("tr");
    row.dataset.bookingRow = "";
    row.dataset.storedBooking = "true";
    row.dataset.bookingId = booking.id;
    row.dataset.packageName = booking.packageName;
    row.dataset.dates = `${formatCustomerDate(booking.startDate, "long")} – ${formatCustomerDate(booking.endDate, "long")}`;
    row.dataset.pax = String(booking.pax);
    row.dataset.payment = booking.paymentStatus;
    row.dataset.amount = formatCustomerRM(booking.total);

    const addCell = (label, text, className = "") => {
      const cell = document.createElement("td");
      cell.dataset.label = label;
      cell.textContent = text;
      if (className) {
        cell.className = className;
      }
      row.append(cell);
      return cell;
    };

    addCell("Booking ID", booking.id, "td-booking-id");
    addCell("Package", booking.packageName);
    addCell("Start date", formatCustomerDate(booking.startDate));
    addCell("End date", formatCustomerDate(booking.endDate));
    addCell("Pax", String(booking.pax));
    const statusCell = document.createElement("td");
    statusCell.dataset.label = "Status";
    const statusBadge = document.createElement("span");
    statusBadge.className = "td-status";
    statusBadge.dataset.bookingStatus = "";
    statusBadge.dataset.status = booking.status;
    statusBadge.textContent = booking.status;
    statusCell.append(statusBadge);
    row.append(statusCell);
    addCell("Payment", booking.paymentStatus, "td-payment");
    const actionsCell = document.createElement("td");
    actionsCell.dataset.label = "Actions";
    const actions = document.createElement("div");
    actions.className = "td-row-actions";
    [
      ["details", "View Details", "td-button td-button-secondary"],
      ["payment", "View Payment", "td-button td-button-secondary"],
      ["cancel", "Cancel Booking", "td-button td-button-danger"]
    ].forEach(([action, label, className]) => {
      const button = document.createElement("button");
      button.className = className;
      button.type = "button";
      button.dataset.bookingAction = action;
      button.textContent = label;
      actions.append(button);
    });
    actionsCell.append(actions);
    row.append(actionsCell);
    bookingsBody.append(row);
  });
}

const bookingSearch = document.querySelector("[data-booking-search]");
const bookingTable = document.querySelector("[data-booking-table]");

if (bookingSearch && bookingTable) {
  const bookingRows = Array.from(bookingTable.querySelectorAll("[data-booking-row]"));
  const emptySearch = document.querySelector("[data-booking-search-empty]");
  const noBookings = document.querySelector("[data-no-bookings]");
  const summaryCounts = {
    total: document.querySelector("[data-summary-total]"),
    confirmed: document.querySelector("[data-summary-confirmed]"),
    cancelled: document.querySelector("[data-summary-cancelled]")
  };
  const bookingDialog = document.querySelector("[data-booking-dialog]");
  const bookingDialogTitle = document.querySelector("[data-booking-dialog-title]");
  const bookingDialogBody = document.querySelector("[data-booking-dialog-body]");

  const updateBookingSummary = () => {
    const statuses = bookingRows.map((row) => row.querySelector("[data-booking-status]").dataset.status);
    summaryCounts.total.textContent = String(bookingRows.length);
    summaryCounts.confirmed.textContent = String(statuses.filter((status) => status === "Confirmed").length);
    summaryCounts.cancelled.textContent = String(statuses.filter((status) => status === "Cancelled").length);
  };

  const filterBookings = () => {
    const query = bookingSearch.value.trim().toLowerCase();
    let visibleCount = 0;

    bookingRows.forEach((row) => {
      const isVisible = `${row.dataset.bookingId} ${row.dataset.packageName}`.toLowerCase().includes(query);
      row.hidden = !isVisible;
      visibleCount += Number(isVisible);
    });

    emptySearch.classList.toggle("is-visible", visibleCount === 0 && bookingRows.length > 0);
    noBookings.classList.toggle("is-visible", bookingRows.length === 0);
    bookingTable.hidden = bookingRows.length === 0;
  };

  const showBookingDialog = (title, lines) => {
    bookingDialogTitle.textContent = title;
    bookingDialogBody.replaceChildren();
    lines.forEach((line) => {
      const paragraph = document.createElement("p");
      paragraph.textContent = line;
      bookingDialogBody.append(paragraph);
    });
    bookingDialog.showModal();
  };

  bookingSearch.addEventListener("input", filterBookings);
  bookingTable.addEventListener("click", (event) => {
    const button = event.target.closest("[data-booking-action]");
    if (!button) {
      return;
    }

    const row = button.closest("[data-booking-row]");
    const id = row.dataset.bookingId;
    const packageName = row.dataset.packageName;
    const status = row.querySelector("[data-booking-status]").dataset.status;

    if (button.dataset.bookingAction === "cancel") {
      if (status === "Completed" || status === "Cancelled" || button.disabled) {
        return;
      }
      if (bookingTable.dataset.serverSubmit === "true") {
        if (!window.confirm(`Request cancellation for booking ${id}?`)) {
          return;
        }
        const cancelForm = document.querySelector("#booking-cancel-form");
        if (!cancelForm) {
          showCustomerToast("Cancellation form is unavailable. Please open My Bookings again.");
          return;
        }
        cancelForm.elements.bookingId.value = id;
        cancelForm.submit();
        return;
      }
      const isStoredBooking = row.dataset.storedBooking === "true";
      const cancelMessage = isStoredBooking
        ? `Cancel booking ${id} for ${packageName}?`
        : `Cancel booking ${id} for ${packageName}? This only changes the sample display.`;
      if (!window.confirm(cancelMessage)) {
        return;
      }

      if (isStoredBooking) {
        try {
          const bookings = readCustomerBookings();
          const savedBooking = bookings.find((booking) => booking.id === id);
          if (!savedBooking) {
            throw new Error(`Saved booking ${id} was not found.`);
          }
          savedBooking.status = "Cancelled";
          savedBooking.paymentStatus = "Cancelled";
          writeCustomerBookings(bookings);
        } catch (error) {
          console.error("Unable to cancel the saved customer booking.", error);
          showCustomerToast("This booking could not be cancelled in browser storage.");
          return;
        }
      }

      const statusBadge = row.querySelector("[data-booking-status]");
      statusBadge.dataset.status = "Cancelled";
      statusBadge.textContent = "Cancelled";
      row.dataset.payment = isStoredBooking ? "Cancelled" : row.dataset.payment;
      row.querySelector(".td-payment").textContent = row.dataset.payment;
      button.disabled = true;
      updateBookingSummary();
      showCustomerToast(isStoredBooking
        ? `Booking ${id} is now cancelled.`
        : `Sample booking ${id} is now marked as cancelled.`);
      return;
    }

    if (button.dataset.bookingAction === "payment") {
      showBookingDialog(`Payment · ${id}`, [
        `Package: ${packageName}`,
        `Payment status: ${row.dataset.payment}`,
        `Amount: ${row.dataset.amount}`,
        "Payment information is sample data for this frontend prototype."
      ]);
      return;
    }

    if (bookingTable.dataset.serverSubmit === "true") {
      const viewUrl = new URL(bookingTable.dataset.handlerUrl, window.location.href);
      viewUrl.searchParams.set("operation", "viewBooking");
      viewUrl.searchParams.set("bookingId", id);
      window.location.assign(viewUrl.toString());
      return;
    }

    showBookingDialog(`Booking · ${id}`, [
      `Package: ${packageName}`,
      `Travel dates: ${row.dataset.dates}`,
      `Participants: ${row.dataset.pax}`,
      `Status: ${status}`,
      `Payment: ${row.dataset.payment}`
    ]);
  });

  document.querySelectorAll("[data-booking-dialog-close]").forEach((button) => {
    button.addEventListener("click", () => {
      bookingDialog.close();
    });
  });

  updateBookingSummary();
  filterBookings();
}

document.querySelectorAll(".td-dialog").forEach((dialog) => {
  dialog.addEventListener("click", (event) => {
    if (event.target === dialog) {
      dialog.close();
    }
  });
});

const calendarGrid = document.querySelector("[data-calendar-grid]");

if (calendarGrid) {
  const trips = {
    langkawi: {
      name: "Island of Legends",
      destination: "Langkawi, Kedah",
      start: "2027-03-12",
      end: "2027-03-15",
      dateLabel: "12–15 March 2027",
      transportation: "Ferry & private van",
      duration: "4 days · 3 nights",
      participants: "2 travellers",
      itinerary: [
        [
          ["08:00", "Meet at Kuala Kedah Jetty", "Kuala Kedah Jetty", "Check in for the morning ferry. Ferry tickets and transfers are included."],
          ["10:00", "Cross to Langkawi", "Andaman Sea", "A scenic ferry crossing to the island."],
          ["13:00", "Check in and settle in", "Kuah · Seaview Hotel", "Drop bags and enjoy a relaxed lunch near the waterfront."],
          ["17:30", "Sunset at the shoreline", "Pantai Cenang", "A free evening to watch the light move across the water."]
        ],
        [
          ["08:30", "Breakfast at the hotel", "Seaview Hotel", "Breakfast is included; meet your driver in the lobby."],
          ["10:00", "Island heritage trail", "Mahsuri Heritage Village", "Discover local stories and the island’s cultural landmarks."],
          ["13:00", "Lunch and harbour views", "Kuah Town", "A leisurely local lunch before the afternoon excursion."],
          ["16:00", "Coastal lookout", "Tanjung Rhu", "Take in the headland and its dramatic, open-sea views."]
        ],
        [
          ["09:00", "Mangrove river cruise", "Kilim Geoforest Park", "Explore quiet waterways with a local naturalist. Boat transfer included."],
          ["13:30", "Free time by the water", "Tanjung Rhu", "Enjoy a relaxed afternoon at the northern shore."],
          ["19:00", "Dinner at leisure", "Pantai Cenang", "Choose from the local waterfront restaurants."]
        ],
        [
          ["08:00", "Breakfast and check-out", "Seaview Hotel", "Settle your room account and meet the group in the lobby."],
          ["10:30", "Ferry to Kuala Kedah", "Langkawi Ferry Terminal", "Return crossing; onward private transfer concludes the trip."]
        ]
      ]
    },
    sabah: {
      name: "At the Edge of the Wild",
      destination: "Kota Kinabalu, Sabah",
      start: "2027-04-08",
      end: "2027-04-12",
      dateLabel: "8–12 April 2027",
      transportation: "Private van & local shuttle",
      duration: "5 days · 4 nights",
      participants: "2 travellers",
      itinerary: [
        [
          ["09:00", "Meet your local host", "Kota Kinabalu Airport", "Private transfer to the city and a short welcome briefing."],
          ["13:00", "Settle into the city", "Harbour House Hotel", "Check in and enjoy an afternoon at your own pace."],
          ["18:00", "Waterfront welcome dinner", "Kota Kinabalu Waterfront", "A relaxed first evening with local Sabah flavours."]
        ],
        [
          ["07:30", "Depart for the highlands", "Kota Kinabalu", "Travel inland by private van through changing mountain scenery."],
          ["11:30", "Rainforest canopy walk", "Poring Hot Springs", "A guided walk among the treetops and forest trails."],
          ["16:00", "Check in among the hills", "Kinabalu Highland Lodge", "Settle into your lodge for two nights."]
        ],
        [
          ["08:00", "Highland breakfast", "Kinabalu Highland Lodge", "A slow start with views towards the mountain."],
          ["10:00", "Mountain village and market", "Kundasang", "Meet local makers and browse seasonal produce."],
          ["15:00", "Forest-edge walk", "Kinabalu Park", "A guided nature walk beneath the mountain canopy."]
        ],
        [
          ["08:30", "Journey to the coast", "Kundasang", "Private transfer descends from the highlands to the coast."],
          ["13:00", "Coastal afternoon", "Kota Kinabalu", "Free time to explore the waterfront and nearby galleries."],
          ["18:30", "Golden-hour harbour", "Tanjung Aru", "Watch the sun set over the South China Sea."]
        ],
        [
          ["08:00", "Breakfast and check-out", "Harbour House Hotel", "A final breakfast before your airport transfer."],
          ["10:00", "Private airport transfer", "Kota Kinabalu Airport", "Your journey concludes at the departures hall."]
        ]
      ]
    }
  };
  const monthHeading = document.querySelector("[data-calendar-month]");
  const selectedTripName = document.querySelector("[data-trip-name]");
  const selectedTripDate = document.querySelector("[data-trip-date]");
  const selectedTripTransport = document.querySelector("[data-trip-transport]");
  const selectedTripDuration = document.querySelector("[data-trip-duration]");
  const selectedTripPax = document.querySelector("[data-trip-pax]");
  const selectedTripStatus = document.querySelector("[data-trip-details] .td-section-heading > .td-status");
  const itinerary = document.querySelector("[data-itinerary]");
  const dayTabs = document.querySelector("[data-day-tabs]");
  let visibleMonth = new Date(2027, 2, 1);
  let selectedDate = "2027-03-12";
  let currentTrip = "langkawi";
  const weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  const dateIsInTrip = (isoDate, trip) => isoDate >= trip.start && isoDate <= trip.end;

  const renderItinerary = (tripKey, dayIndex) => {
    const trip = trips[tripKey];
    itinerary.replaceChildren();
    trip.itinerary[dayIndex].forEach(([time, activity, place, description]) => {
      const item = document.createElement("li");
      item.className = "td-itinerary-item";
      const timeLabel = document.createElement("span");
      timeLabel.className = "td-itinerary-time";
      timeLabel.textContent = time;
      const copy = document.createElement("div");
      const title = document.createElement("h4");
      title.textContent = activity;
      const location = document.createElement("p");
      location.className = "td-itinerary-place";
      location.textContent = place;
      const detail = document.createElement("p");
      detail.textContent = description;
      copy.append(title, location, detail);
      item.append(timeLabel, copy);
      itinerary.append(item);
    });
  };

  const renderDayTabs = (tripKey) => {
    dayTabs.replaceChildren();
    trips[tripKey].itinerary.forEach((_, index) => {
      const tab = document.createElement("button");
      tab.className = "td-day-tab";
      tab.type = "button";
      tab.textContent = `Day ${index + 1}`;
      tab.setAttribute("role", "tab");
      tab.setAttribute("aria-selected", String(index === 0));
      tab.addEventListener("click", () => {
        dayTabs.querySelectorAll(".td-day-tab").forEach((button) => {
          button.setAttribute("aria-selected", String(button === tab));
        });
        renderItinerary(tripKey, index);
      });
      dayTabs.append(tab);
    });
    renderItinerary(tripKey, 0);
  };

  const showTrip = (tripKey, date) => {
    const trip = trips[tripKey];
    currentTrip = tripKey;
    selectedDate = date;
    selectedTripName.textContent = trip.name;
    selectedTripDate.textContent = `${trip.dateLabel} · ${trip.destination}`;
    selectedTripTransport.textContent = trip.transportation;
    selectedTripDuration.textContent = trip.duration;
    selectedTripPax.textContent = trip.participants;
    selectedTripStatus.hidden = false;
    document.querySelectorAll("[data-trip-select]").forEach((button) => {
      button.classList.toggle("is-selected", button.dataset.tripSelect === tripKey);
    });
    renderDayTabs(tripKey);
    renderCalendar();
  };

  function renderCalendar() {
    const year = visibleMonth.getFullYear();
    const month = visibleMonth.getMonth();
    monthHeading.textContent = new Intl.DateTimeFormat("en", { month: "long", year: "numeric" }).format(visibleMonth);
    calendarGrid.replaceChildren();
    weekdays.forEach((weekday) => {
      const label = document.createElement("span");
      label.className = "td-calendar-weekday";
      label.setAttribute("role", "columnheader");
      label.textContent = weekday;
      calendarGrid.append(label);
    });

    const firstWeekday = (new Date(year, month, 1).getDay() + 6) % 7;
    const daysInMonth = new Date(year, month + 1, 0).getDate();
    for (let blank = 0; blank < firstWeekday; blank += 1) {
      const spacer = document.createElement("span");
      spacer.className = "td-calendar-day is-outside";
      spacer.setAttribute("aria-hidden", "true");
      calendarGrid.append(spacer);
    }

    for (let day = 1; day <= daysInMonth; day += 1) {
      const isoDate = `${year}-${String(month + 1).padStart(2, "0")}-${String(day).padStart(2, "0")}`;
      const tripEntry = Object.entries(trips).find(([, trip]) => dateIsInTrip(isoDate, trip));
      const cell = document.createElement("button");
      cell.className = "td-calendar-day";
      cell.type = "button";
      cell.setAttribute("role", "gridcell");
      cell.textContent = String(day);
      cell.setAttribute("aria-label", new Intl.DateTimeFormat("en", { dateStyle: "long" }).format(new Date(year, month, day)));
      if (tripEntry) {
        cell.classList.add("has-trip");
        cell.setAttribute("aria-label", `${cell.getAttribute("aria-label")}, ${trips[tripEntry[0]].name}`);
      }
      if (isoDate === selectedDate) {
        cell.classList.add("is-selected");
        cell.setAttribute("aria-pressed", "true");
      } else {
        cell.setAttribute("aria-pressed", "false");
      }
      cell.addEventListener("click", () => {
        if (tripEntry) {
          showTrip(tripEntry[0], isoDate);
          return;
        }
        selectedDate = isoDate;
        renderCalendar();
        selectedTripName.textContent = "No trip scheduled";
        selectedTripDate.textContent = new Intl.DateTimeFormat("en", { dateStyle: "long" }).format(new Date(year, month, day));
        selectedTripTransport.textContent = "—";
        selectedTripDuration.textContent = "—";
        selectedTripPax.textContent = "—";
        selectedTripStatus.hidden = true;
        dayTabs.replaceChildren();
        itinerary.replaceChildren();
      });
      calendarGrid.append(cell);
    }
  }

  document.querySelector("[data-calendar-prev]").addEventListener("click", () => {
    visibleMonth = new Date(visibleMonth.getFullYear(), visibleMonth.getMonth() - 1, 1);
    renderCalendar();
  });
  document.querySelector("[data-calendar-next]").addEventListener("click", () => {
    visibleMonth = new Date(visibleMonth.getFullYear(), visibleMonth.getMonth() + 1, 1);
    renderCalendar();
  });
  document.querySelectorAll("[data-trip-select]").forEach((button) => {
    button.addEventListener("click", () => {
      const trip = trips[button.dataset.tripSelect];
      visibleMonth = new Date(`${trip.start}T00:00:00`);
      showTrip(button.dataset.tripSelect, trip.start);
    });
  });
  renderCalendar();
  showTrip(currentTrip, selectedDate);
}

const paymentsBody = document.querySelector("[data-payments-body]");

if (paymentsBody) {
  const savedBookings = readCustomerBookingsForDisplay();
  const breakdownGrid = document.querySelector("[data-payment-breakdown]");

  savedBookings.forEach((booking) => {
    const tripDate = `${formatCustomerDate(booking.startDate, "long")} – ${formatCustomerDate(booking.endDate, "long")}`;
    const total = Number(booking.total);
    const paid = Number(booking.amountPaid) || 0;
    const balance = Math.max(0, total - paid);
    const row = document.createElement("tr");
    row.dataset.paymentRow = "";
    row.dataset.storedBooking = "true";
    row.dataset.bookingId = booking.id;
    row.dataset.packageName = booking.packageName;
    row.dataset.tripDate = tripDate;
    row.dataset.total = String(total);
    row.dataset.paid = String(paid);
    row.dataset.balance = String(balance);
    row.dataset.status = booking.paymentStatus;
    row.dataset.date = "Pending";

    const bookingCell = document.createElement("td");
    bookingCell.dataset.label = "Booking";
    const packageName = document.createElement("strong");
    packageName.textContent = booking.packageName;
    const bookingMeta = document.createElement("small");
    bookingMeta.textContent = `${booking.id} · ${formatCustomerDate(booking.startDate)}–${formatCustomerDate(booking.endDate)}`;
    bookingCell.append(packageName, bookingMeta);

    const createPaymentCell = (label, text) => {
      const cell = document.createElement("td");
      cell.dataset.label = label;
      cell.textContent = text;
      return cell;
    };

    const statusCell = document.createElement("td");
    statusCell.dataset.label = "Status";
    const statusBadge = document.createElement("span");
    statusBadge.className = "td-status";
    statusBadge.dataset.status = booking.paymentStatus;
    statusBadge.textContent = booking.paymentStatus;
    statusCell.append(statusBadge);

    const actionCell = document.createElement("td");
    actionCell.dataset.label = "Action";
    const receiptButton = document.createElement("button");
    receiptButton.className = "td-button td-button-secondary";
    receiptButton.type = "button";
    receiptButton.dataset.receiptOpen = "";
    receiptButton.textContent = "View Receipt";
    actionCell.append(receiptButton);

    row.append(
      bookingCell,
      createPaymentCell("Total Price", formatCustomerRM(total)),
      createPaymentCell("Paid So Far", formatCustomerRM(paid)),
      createPaymentCell("Balance to Pay", formatCustomerRM(balance)),
      statusCell,
      actionCell
    );
    paymentsBody.append(row);

    if (breakdownGrid) {
      const card = document.createElement("article");
      card.className = "td-breakdown-card";
      const heading = document.createElement("h3");
      heading.textContent = booking.packageName;
      const bookingId = document.createElement("span");
      bookingId.textContent = booking.id;
      heading.append(bookingId);
      const list = document.createElement("dl");
      const lines = [
        [`Package fare · ${booking.pax} travellers`, formatCustomerRM(booking.originalPrice)],
        ["Transportation cost", formatCustomerRM(booking.transportationCost)],
        ["Meals option", booking.mealsOption],
        ["Hotel option and surcharge", `${booking.hotel} · ${formatCustomerRM(booking.hotelSurcharge)}`],
        ["Booking-date discount", `− ${formatCustomerRM(booking.bookingDateDiscount)}`],
        ["Seasonal discount", `− ${formatCustomerRM(booking.seasonalDiscount)}${booking.seasonalOfferName ? ` · ${booking.seasonalOfferName}` : ""}`],
        ["Permanent group discount", `− ${formatCustomerRM(booking.groupDiscount)}`],
        ["Paid / balance", `${formatCustomerRM(paid)} / ${formatCustomerRM(balance)}`]
      ];
      lines.forEach(([label, value]) => {
        const line = document.createElement("div");
        const term = document.createElement("dt");
        const description = document.createElement("dd");
        term.textContent = label;
        description.textContent = value;
        line.append(term, description);
        list.append(line);
      });
      const totalLine = document.createElement("div");
      totalLine.className = "td-breakdown-total";
      const totalTerm = document.createElement("dt");
      const totalDescription = document.createElement("dd");
      totalTerm.textContent = "Total price";
      totalDescription.textContent = formatCustomerRM(total);
      totalLine.append(totalTerm, totalDescription);
      list.append(totalLine);
      card.append(heading, list);
      breakdownGrid.append(card);
    }
  });

  const paymentRows = Array.from(paymentsBody.querySelectorAll("[data-payment-row]"));
  const paidCount = paymentRows.filter((row) => row.dataset.status === "Paid").length;
  const awaitingCount = paymentRows.filter((row) =>
    row.dataset.status !== "Paid" && row.dataset.status !== "Cancelled"
  ).length;
  const paidSummary = document.querySelector("[data-payment-summary-paid]");
  const awaitingSummary = document.querySelector("[data-payment-summary-awaiting]");
  if (paidSummary) {
    paidSummary.textContent = String(paidCount);
  }
  if (awaitingSummary) {
    awaitingSummary.textContent = String(awaitingCount);
  }
}

const receiptDialog = document.querySelector("[data-receipt-dialog]");

if (receiptDialog) {
  const receiptContent = document.querySelector("[data-receipt-content]");
  const formatRM = (amount) => `RM ${Number(amount).toLocaleString("en-MY")}`;
  document.querySelectorAll("[data-payment-row]").forEach((row) => {
    row.querySelector("[data-receipt-open]").addEventListener("click", () => {
      receiptContent.replaceChildren();
      const receipt = document.createElement("div");
      receipt.className = "td-receipt";
      const brand = document.createElement("p");
      brand.className = "td-receipt-brand";
      brand.textContent = "TIGO Travel & Tours";
      const details = [
        ["Receipt number", `RCPT-${row.dataset.bookingId.replace("TIGO-", "")}-01`],
        ["Booking ID", row.dataset.bookingId],
        ["Customer name", "Aina Noor"],
        ["Package name", row.dataset.packageName],
        ["Trip date", row.dataset.tripDate],
        ["Total price", formatRM(row.dataset.total)],
        ["Amount paid", formatRM(row.dataset.paid)],
        ["Balance", formatRM(row.dataset.balance)],
        ["Payment date", row.dataset.date],
        ["Payment status", row.dataset.status]
      ];
      const list = document.createElement("dl");
      details.forEach(([label, value]) => {
        const entry = document.createElement("div");
        const term = document.createElement("dt");
        const description = document.createElement("dd");
        term.textContent = label;
        description.textContent = value;
        entry.append(term, description);
        list.append(entry);
      });
      receipt.append(brand, list);
      receiptContent.append(receipt);
      receiptDialog.showModal();
    });
  });
  document.querySelectorAll("[data-receipt-close]").forEach((button) => {
    button.addEventListener("click", () => receiptDialog.close());
  });
}

const discountSearch = document.querySelector("[data-discount-search]");

if (discountSearch) {
  const cards = Array.from(document.querySelectorAll("[data-discount-card]"));
  const emptyState = document.querySelector("[data-discount-empty]");
  discountSearch.addEventListener("input", () => {
    const query = discountSearch.value.trim().toLowerCase();
    let visibleCount = 0;
    cards.forEach((card) => {
      const isVisible = card.dataset.discountName.toLowerCase().includes(query);
      card.hidden = !isVisible;
      visibleCount += Number(isVisible);
    });
    emptyState.hidden = visibleCount > 0;
  });
}

const reviewForm = document.querySelector("[data-review-form]");

if (reviewForm) {
  const bookingSelect = reviewForm.querySelector("[data-review-booking]");
  const packageInput = reviewForm.querySelector("[data-review-package]");
  const destinationInput = reviewForm.querySelector("[data-review-destination]");
  const dateInput = reviewForm.querySelector("[data-review-date]");
  const commentInput = reviewForm.querySelector("[data-review-comment]");
  const ratingInput = reviewForm.querySelector("[data-rating-value]");
  const starButtons = Array.from(reviewForm.querySelectorAll("[data-rating]"));
  const feedback = reviewForm.querySelector("[data-review-feedback]");
  const reviewList = document.querySelector("[data-review-list]");
  const emptyState = document.querySelector("[data-review-empty]");
  const completedBookings = [
    { id: "TIGO-22811", packageName: "At the Edge of the Wild", destination: "Sabah" },
    { id: "TIGO-22902", packageName: "Where the Tide Turns", destination: "Redang Island" }
  ];
  const reviews = [];
  let editingReviewId = "";
  const today = new Date();
  const todayIso = new Date(today.getTime() - today.getTimezoneOffset() * 60000).toISOString().slice(0, 10);
  dateInput.max = todayIso;

  const initialCard = reviewList.querySelector("[data-review-card]");
  if (initialCard) {
    reviews.push({
      id: initialCard.dataset.reviewId,
      booking: initialCard.dataset.booking,
      packageName: initialCard.dataset.package,
      destination: initialCard.dataset.destination,
      rating: Number(initialCard.dataset.rating),
      date: initialCard.dataset.date,
      comment: initialCard.dataset.comment
    });
  }

  const updateRating = (rating) => {
    ratingInput.value = String(rating);
    starButtons.forEach((button) => {
      const isSelected = Number(button.dataset.rating) <= rating;
      button.classList.toggle("is-active", isSelected);
      button.setAttribute("aria-pressed", String(Number(button.dataset.rating) === rating));
    });
  };

  const refreshBookingOptions = () => {
    Array.from(bookingSelect.options).forEach((option) => {
      if (!option.value) return;
      const alreadyReviewed = reviews.some((review) => review.booking === option.value && review.id !== editingReviewId);
      option.disabled = alreadyReviewed;
      if (alreadyReviewed) option.textContent = `${option.value} · Already reviewed`;
      else {
        const booking = completedBookings.find((item) => item.id === option.value);
        option.textContent = `${booking.id} · ${booking.packageName} — ${booking.destination}`;
      }
    });
  };

  const renderReviews = () => {
    reviewList.replaceChildren();
    reviews.forEach((review) => {
      const card = document.createElement("article");
      card.className = "td-review-card";
      card.dataset.reviewCard = "";
      const head = document.createElement("div");
      head.className = "td-review-card-top";
      const titleGroup = document.createElement("div");
      const destination = document.createElement("p");
      destination.className = "td-package-destination";
      destination.textContent = review.destination;
      const title = document.createElement("h3");
      title.textContent = review.packageName;
      titleGroup.append(destination, title);
      const stars = document.createElement("span");
      stars.className = "td-review-stars";
      stars.setAttribute("aria-label", `${review.rating} out of 5 stars`);
      stars.textContent = "★".repeat(review.rating) + "☆".repeat(5 - review.rating);
      head.append(titleGroup, stars);
      const comment = document.createElement("p");
      comment.className = "td-review-comment";
      comment.textContent = review.comment;
      const foot = document.createElement("div");
      foot.className = "td-review-card-foot";
      const dateText = document.createElement("span");
      dateText.textContent = `${new Intl.DateTimeFormat("en", { dateStyle: "medium" }).format(new Date(`${review.date}T00:00:00`))} · ${review.booking}`;
      const actions = document.createElement("div");
      actions.className = "td-row-actions";
      const edit = document.createElement("button");
      edit.className = "td-button td-button-secondary";
      edit.type = "button";
      edit.textContent = "Edit";
      edit.dataset.reviewEdit = "";
      edit.addEventListener("click", () => {
        editingReviewId = review.id;
        refreshBookingOptions();
        bookingSelect.value = review.booking;
        packageInput.value = review.packageName;
        destinationInput.value = review.destination;
        dateInput.value = review.date;
        commentInput.value = review.comment;
        updateRating(review.rating);
        reviewForm.querySelector("[data-review-submit]").textContent = "Save Review";
        feedback.textContent = "Editing your review. Save changes or clear the form to cancel.";
        feedback.classList.add("is-visible");
        reviewForm.scrollIntoView({ behavior: "smooth", block: "start" });
      });
      const remove = document.createElement("button");
      remove.className = "td-button td-button-danger";
      remove.type = "button";
      remove.textContent = "Delete";
      remove.dataset.reviewDelete = "";
      remove.addEventListener("click", () => {
        if (!window.confirm(`Delete your review for ${review.packageName}?`)) return;
        reviews.splice(reviews.findIndex((item) => item.id === review.id), 1);
        if (editingReviewId === review.id) reviewForm.reset();
        renderReviews();
      });
      actions.append(edit, remove);
      foot.append(dateText, actions);
      card.append(head, comment, foot);
      reviewList.append(card);
    });
    emptyState.hidden = reviews.length > 0;
    document.querySelector("[data-review-total]").textContent = String(reviews.length);
    document.querySelector("[data-review-submitted]").textContent = String(reviews.length);
    const average = reviews.length
      ? reviews.reduce((total, review) => total + review.rating, 0) / reviews.length
      : 0;
    document.querySelector("[data-review-average]").textContent = `${average.toFixed(1)} ★`;
    refreshBookingOptions();
  };

  bookingSelect.addEventListener("change", () => {
    const option = bookingSelect.selectedOptions[0];
    packageInput.value = option.dataset.package || "";
    destinationInput.value = option.dataset.destination || "";
  });
  starButtons.forEach((button) => {
    button.addEventListener("click", () => updateRating(Number(button.dataset.rating)));
  });
  reviewForm.addEventListener("submit", (event) => {
    event.preventDefault();
    feedback.classList.remove("is-visible");
    if (!reviewForm.reportValidity()) return;
    if (!ratingInput.value) {
      feedback.textContent = "Please choose a rating from 1 to 5 stars.";
      feedback.classList.add("is-visible");
      return;
    }
    const selectedBooking = bookingSelect.value;
    const duplicate = reviews.some((review) => review.booking === selectedBooking && review.id !== editingReviewId);
    if (duplicate) {
      feedback.textContent = "This booking already has a review. Edit or delete it before submitting another.";
      feedback.classList.add("is-visible");
      return;
    }
    const booking = completedBookings.find((item) => item.id === selectedBooking);
    const review = {
      id: editingReviewId || `review-${Date.now()}`,
      booking: selectedBooking,
      packageName: booking.packageName,
      destination: booking.destination,
      rating: Number(ratingInput.value),
      date: dateInput.value,
      comment: commentInput.value.trim()
    };
    const existingIndex = reviews.findIndex((item) => item.id === editingReviewId);
    if (existingIndex >= 0) reviews[existingIndex] = review;
    else reviews.push(review);
    renderReviews();
    reviewForm.reset();
    window.setTimeout(() => {
      feedback.textContent = "Your review is shown in this prototype only; it has not been submitted to a service.";
      feedback.classList.add("is-visible");
    }, 0);
  });
  reviewForm.addEventListener("reset", () => {
    window.setTimeout(() => {
      editingReviewId = "";
      updateRating(0);
      packageInput.value = "";
      destinationInput.value = "";
      dateInput.max = todayIso;
      reviewForm.querySelector("[data-review-submit]").textContent = "Submit Review";
      feedback.textContent = "";
      feedback.classList.remove("is-visible");
      refreshBookingOptions();
    }, 0);
  });
  renderReviews();
}

const profileForm = document.querySelector("[data-profile-form]");

if (profileForm) {
  const profileFields = Array.from(profileForm.querySelectorAll("[data-profile-field]"));
  const editButton = document.querySelector("[data-profile-edit]");
  const saveButton = document.querySelector("[data-profile-save]");
  const cancelButton = document.querySelector("[data-profile-cancel]");
  const feedback = document.querySelector("[data-profile-feedback]");
  const startingValues = profileFields.map((field) => field.value);
  const setEditing = (isEditing) => {
    profileFields.forEach((field) => {
      field.disabled = !isEditing;
    });
    saveButton.hidden = !isEditing;
    cancelButton.hidden = !isEditing;
    editButton.hidden = isEditing;
  };
  setEditing(false);
  editButton.addEventListener("click", () => {
    feedback.textContent = "";
    feedback.classList.remove("is-visible");
    setEditing(true);
    profileFields[0].focus();
  });
  cancelButton.addEventListener("click", () => {
    profileFields.forEach((field, index) => {
      field.value = startingValues[index];
    });
    feedback.textContent = "";
    feedback.classList.remove("is-visible");
    setEditing(false);
  });
  profileForm.addEventListener("submit", (event) => {
    event.preventDefault();
    profileFields.find((field) => field.name === "phone").setCustomValidity("");
    if (!profileForm.reportValidity()) return;
    const name = profileForm.elements.fullName.value.trim();
    const email = profileForm.elements.email.value.trim();
    const initials = name.split(/\s+/).slice(0, 2).map((part) => part.charAt(0)).join("").toUpperCase();
    document.querySelector("[data-profile-display-name]").textContent = name;
    document.querySelector("[data-profile-overview-name]").textContent = name;
    document.querySelector("[data-profile-overview-email]").textContent = email;
    document.querySelectorAll(".td-topbar .td-avatar, .td-profile-avatar").forEach((avatar) => {
      avatar.textContent = initials;
    });
    profileFields.forEach((field, index) => {
      startingValues[index] = field.value;
    });
    setEditing(false);
    feedback.textContent = "Your profile preview has been updated on this page only. Nothing was saved to a database.";
    feedback.classList.add("is-visible");
  });
}

const passwordForm = document.querySelector("[data-password-form]");

if (passwordForm) {
  const newPassword = passwordForm.querySelector("[data-new-password]");
  const confirmPassword = passwordForm.querySelector("[data-confirm-new-password]");
  const feedback = passwordForm.querySelector("[data-password-feedback]");
  const validatePasswordMatch = () => {
    confirmPassword.setCustomValidity(
      confirmPassword.value && confirmPassword.value !== newPassword.value
        ? "New passwords do not match."
        : ""
    );
  };
  newPassword.addEventListener("input", validatePasswordMatch);
  confirmPassword.addEventListener("input", validatePasswordMatch);
  passwordForm.addEventListener("submit", (event) => {
    event.preventDefault();
    validatePasswordMatch();
    if (!passwordForm.reportValidity()) return;
    passwordForm.querySelectorAll('input[type="password"]').forEach((input) => {
      input.value = "";
    });
    feedback.textContent = "Password fields passed the demo checks. No password was changed or saved.";
    feedback.classList.add("is-visible");
  });
  passwordForm.addEventListener("reset", () => {
    window.setTimeout(() => {
      confirmPassword.setCustomValidity("");
      feedback.textContent = "";
      feedback.classList.remove("is-visible");
    }, 0);
  });
}

// Shared Admin frontend interactions
const adminSidebarToggle = document.querySelector("[data-admin-sidebar-toggle]");
if (adminSidebarToggle) {
  adminSidebarToggle.addEventListener("click", () => {
    if (window.innerWidth <= 760) {
      document.querySelector(".admin-sidebar")?.classList.toggle("is-mobile-open");
    } else {
      document.body.classList.toggle("admin-sidebar-collapsed");
    }
  });
}

const showAdminToast = (message) => {
  let toast = document.querySelector("[data-admin-toast]");
  if (!toast) {
    toast = document.createElement("div");
    toast.className = "admin-toast";
    toast.setAttribute("role", "status");
    toast.dataset.adminToast = "";
    document.body.append(toast);
  }
  toast.textContent = message;
  toast.hidden = false;
  window.clearTimeout(showAdminToast.timer);
  showAdminToast.timer = window.setTimeout(() => { toast.hidden = true; }, 3600);
};

const packageDialog = document.querySelector("#package-form");
const packageForm = packageDialog?.querySelector("[data-package-form]");

if (packageDialog && packageForm) {
  const stepPanels = Array.from(packageForm.querySelectorAll("[data-package-step-panel]"));
  const stepFooter = packageForm.querySelector("[data-package-step-footer]");
  const stepIndicators = Array.from(packageDialog.querySelectorAll("[data-package-step-indicator]"));
  const durationInput = packageForm.querySelector("[data-package-duration]");
  const nightsInput = packageForm.querySelector("[data-package-nights]");
  const manualNights = packageForm.querySelector("[data-package-manual-nights]");
  const startDate = packageForm.querySelector("[data-package-start-date]");
  const endDate = packageForm.querySelector("[data-package-end-date]");
  const activityTabs = packageForm.querySelector("[data-package-day-tabs]");
  const activityPanels = packageForm.querySelector("[data-package-day-panels]");
  const activityError = packageForm.querySelector("[data-package-activity-error]");
  const activityAddButton = packageForm.querySelector("[data-package-add-day-activity]");
  const stepTwoError = packageForm.querySelector("[data-package-step2-error]");
  const saveSuccess = packageForm.querySelector("[data-package-save-success]");
  const saveSuccessCopy = packageForm.querySelector("[data-package-save-copy]");
  const createCustomVersion = packageForm.querySelector("[data-package-create-custom]");
  const activityDays = [];
  let activeDay = 0;
  let activeStep = 1;
  let activityValidationAttempted = false;

  const setControlsDisabled = (container, disabled) => {
    container.querySelectorAll("input, select, textarea, button").forEach((control) => {
      control.disabled = disabled;
    });
  };

  const selectedPackageType = () =>
    packageForm.querySelector("[data-package-type]:checked")?.value || "standard";

  const updateDayPanelControls = () => {
    activityPanels.querySelectorAll("[data-package-day-panel]").forEach((panel) => {
      setControlsDisabled(panel, activeStep !== 1 || Number(panel.dataset.packageDayPanel) !== activeDay);
    });
  };

  const updateHotelFields = () => {
    const hotelFields = packageForm.querySelector("[data-package-standard-hotel-fields]");
    const showHotelFields =
      activeStep === 2 &&
      selectedPackageType() === "standard" &&
      packageForm.querySelector("[data-package-hotel-choice]").value === "include";
    hotelFields.hidden = !showHotelFields;
    setControlsDisabled(hotelFields, !showHotelFields);
  };

  const updatePackageDetails = () => {
    packageForm.querySelectorAll("[data-package-details]").forEach((panel) => {
      const visible =
        activeStep === 2 && panel.dataset.packageDetails === selectedPackageType();
      panel.hidden = !visible;
      setControlsDisabled(panel, !visible);
    });
    updateHotelFields();
  };

  const setStep = (step) => {
    activeStep = step;
    stepPanels.forEach((panel) => {
      const visible = Number(panel.dataset.packageStepPanel) === step;
      panel.hidden = !visible;
      setControlsDisabled(panel, !visible);
    });
    stepIndicators.forEach((indicator) => {
      if (Number(indicator.dataset.packageStepIndicator) === step) {
        indicator.setAttribute("aria-current", "step");
      } else {
        indicator.removeAttribute("aria-current");
      }
    });
    stepFooter.hidden = step !== 2;
    setControlsDisabled(stepFooter, step !== 2);
    updatePackageDetails();
    updateDayPanelControls();
  };

  const getDurationDays = () => {
    const days = Number(durationInput.value);
    return Number.isInteger(days) && days > 0 ? days : 0;
  };

  const getCompletedActivityCount = (activities) =>
    activities.filter((activity) => activity.title.trim()).length;

  const updateDayTabCounts = () => {
    activityTabs.querySelectorAll("[data-package-day-tab]").forEach((tab) => {
      const dayIndex = Number(tab.dataset.packageDayTab);
      const activities = activityDays[dayIndex] || [];
      const count = tab.querySelector("[data-package-day-count]");
      count.textContent = `${activities.length} rows · ${getCompletedActivityCount(activities)}/3 complete`;
    });
  };

  const renderActivityDays = () => {
    const dayCount = getDurationDays();
    activityTabs.replaceChildren();
    activityPanels.replaceChildren();

    if (!dayCount) {
      const emptyState = document.createElement("p");
      emptyState.className = "package-activity-empty";
      emptyState.textContent = "Enter a travel duration to create day tabs and activities.";
      activityPanels.append(emptyState);
      return;
    }

    for (let dayIndex = 0; dayIndex < dayCount; dayIndex += 1) {
      if (!Array.isArray(activityDays[dayIndex])) {
        activityDays[dayIndex] = [
          { title: "", description: "" },
          { title: "", description: "" },
          { title: "", description: "" }
        ];
      }

      const tab = document.createElement("button");
      tab.className = "package-activity-tab";
      tab.type = "button";
      tab.setAttribute("role", "tab");
      tab.setAttribute("aria-selected", String(dayIndex === activeDay));
      tab.setAttribute("aria-controls", `package-day-panel-${dayIndex + 1}`);
      tab.dataset.packageDayTab = String(dayIndex);
      const tabTitle = document.createElement("strong");
      tabTitle.textContent = `Day ${dayIndex + 1}`;
      const tabCount = document.createElement("span");
      tabCount.dataset.packageDayCount = "";
      tab.append(tabTitle, tabCount);
      activityTabs.append(tab);

      const panel = document.createElement("section");
      panel.id = `package-day-panel-${dayIndex + 1}`;
      panel.className = "package-activity-list";
      panel.setAttribute("role", "tabpanel");
      panel.setAttribute("aria-label", `Activities for day ${dayIndex + 1}`);
      panel.dataset.packageDayPanel = String(dayIndex);
      panel.hidden = dayIndex !== activeDay;

      activityDays[dayIndex].forEach((activity, activityIndex) => {
        const row = document.createElement("div");
        row.className = "package-activity-row";

        const titleField = document.createElement("div");
        titleField.className = "admin-field";
        const titleLabel = document.createElement("label");
        const titleId = `package-day-${dayIndex + 1}-activity-${activityIndex + 1}`;
        titleLabel.htmlFor = titleId;
        titleLabel.textContent = `Activity ${activityIndex + 1} · Name *`;
        const titleInput = document.createElement("input");
        titleInput.className = "admin-form-control";
        titleInput.id = titleId;
        titleInput.type = "text";
        titleInput.maxLength = 120;
        titleInput.required = true;
        titleInput.value = activity.title;
        titleInput.dataset.activityDay = String(dayIndex);
        titleInput.dataset.activityIndex = String(activityIndex);
        titleInput.dataset.activityField = "title";
        titleField.append(titleLabel, titleInput);

        const descriptionField = document.createElement("div");
        descriptionField.className = "admin-field";
        const descriptionLabel = document.createElement("label");
        const descriptionId = `package-day-${dayIndex + 1}-activity-${activityIndex + 1}-description`;
        descriptionLabel.htmlFor = descriptionId;
        descriptionLabel.textContent = "Activity details · Optional";
        const descriptionInput = document.createElement("textarea");
        descriptionInput.className = "admin-form-control";
        descriptionInput.id = descriptionId;
        descriptionInput.rows = 1;
        descriptionInput.maxLength = 300;
        descriptionInput.value = activity.description;
        descriptionInput.dataset.activityDay = String(dayIndex);
        descriptionInput.dataset.activityIndex = String(activityIndex);
        descriptionInput.dataset.activityField = "description";
        descriptionField.append(descriptionLabel, descriptionInput);

        const removeButton = document.createElement("button");
        removeButton.className = "admin-button admin-button-secondary admin-button-small";
        removeButton.type = "button";
        removeButton.textContent = "Remove";
        removeButton.dataset.removeActivityDay = String(dayIndex);
        removeButton.dataset.removeActivityIndex = String(activityIndex);
        removeButton.setAttribute("aria-label", `Remove activity ${activityIndex + 1} from day ${dayIndex + 1}`);
        row.append(titleField, descriptionField, removeButton);
        panel.append(row);
      });

      activityPanels.append(panel);
    }

    updateDayTabCounts();
    updateDayPanelControls();
  };

  const getActivityIssue = () => {
    const dayCount = getDurationDays();
    if (!dayCount) return null;

    for (let dayIndex = 0; dayIndex < dayCount; dayIndex += 1) {
      const activities = activityDays[dayIndex] || [];
      const completed = getCompletedActivityCount(activities);
      if (activities.length !== 3 || completed !== 3) {
        return { dayIndex, rowCount: activities.length, completed };
      }
    }
    return null;
  };

  const updateActivityError = () => {
    const issue = getActivityIssue();
    if (!issue) {
      activityError.hidden = true;
      activityError.textContent = "";
      return;
    }
    activityError.textContent =
      `Day ${issue.dayIndex + 1} needs exactly three completed activities. ` +
      `It currently has ${issue.rowCount} rows and ${issue.completed} completed names.`;
    activityError.hidden = false;
  };

  const validateActivityPlan = () => {
    const issue = getActivityIssue();
    if (!issue) {
      activityError.hidden = true;
      activityError.textContent = "";
      return true;
    }
    activeDay = issue.dayIndex;
    renderActivityDays();
    updateActivityError();
    activityTabs.querySelector(`[data-package-day-tab="${activeDay}"]`)?.scrollIntoView({ block: "nearest" });
    return false;
  };

  const updateDateRange = () => {
    endDate.min = startDate.value;
    endDate.setCustomValidity(
      startDate.value && endDate.value && endDate.value < startDate.value
        ? "Availability end date must not be before the start date."
        : ""
    );
  };

  const resetPackageForm = () => {
    packageForm.reset();
    activityDays.length = 0;
    activeDay = 0;
    activityValidationAttempted = false;
    activityError.hidden = true;
    stepTwoError.hidden = true;
    saveSuccess.hidden = true;
    createCustomVersion.hidden = true;
    manualNights.checked = false;
    nightsInput.readOnly = true;
    nightsInput.value = "0";
    updateDateRange();
    renderActivityDays();
    setStep(1);
  };

  const preparePackageForm = (button) => {
    resetPackageForm();
    const heading = packageDialog.querySelector("[data-admin-dialog-title]");
    if (heading) heading.textContent = button.dataset.dialogTitle || "Add Package";
    if (button.dataset.dialogTitle !== "Edit Package") return;

    const cells = Array.from(button.closest("[data-admin-row]")?.querySelectorAll("td") || []);
    if (cells.length < 6) return;

    packageForm.querySelector("#package-name").value = cells[0].textContent.trim();
    packageForm.querySelector("#package-location").value = cells[2].textContent.trim();
    const packageType = cells[1].textContent.trim().toLowerCase() === "custom" ? "custom" : "standard";
    packageForm.querySelector(`[data-package-type][value="${packageType}"]`).checked = true;

    const durationMatch = cells[4].textContent.match(/(\d+)\s*D\s*\/\s*(\d+)\s*N/i);
    if (durationMatch) {
      durationInput.value = durationMatch[1];
      nightsInput.value = durationMatch[2];
      manualNights.checked = true;
      nightsInput.readOnly = false;
      renderActivityDays();
    }

    if (packageType === "standard") {
      const price = cells[3].textContent.replace(/[^\d.]/g, "");
      const capacity = cells[5].textContent.replace(/[^\d]/g, "");
      if (price) packageForm.querySelector("#standard-price").value = price;
      if (capacity) packageForm.querySelector("#standard-capacity").value = capacity;
    }
  };
  packageForm.addEventListener("package-form-prepare", (event) => {
    preparePackageForm(event.detail.trigger);
  });

  durationInput.addEventListener("input", () => {
    if (!manualNights.checked) {
      const days = getDurationDays();
      nightsInput.value = days ? String(days - 1) : "0";
    }
    const days = getDurationDays();
    if (activeDay >= days) activeDay = Math.max(0, days - 1);
    renderActivityDays();
    if (activityValidationAttempted || !activityError.hidden) updateActivityError();
  });

  manualNights.addEventListener("change", () => {
    nightsInput.readOnly = !manualNights.checked;
    if (!manualNights.checked) {
      const days = getDurationDays();
      nightsInput.value = days ? String(days - 1) : "0";
    }
  });

  startDate.addEventListener("input", updateDateRange);
  endDate.addEventListener("input", updateDateRange);

  packageForm.querySelectorAll("[data-package-type]").forEach((radio) => {
    radio.addEventListener("change", updatePackageDetails);
  });
  packageForm.querySelector("[data-package-hotel-choice]").addEventListener("change", updateHotelFields);

  activityTabs.addEventListener("click", (event) => {
    const tab = event.target.closest("[data-package-day-tab]");
    if (!tab) return;
    activeDay = Number(tab.dataset.packageDayTab);
    renderActivityDays();
  });

  activityPanels.addEventListener("input", (event) => {
    const input = event.target;
    if (!input.matches("[data-activity-field]")) return;
    const dayIndex = Number(input.dataset.activityDay);
    const activityIndex = Number(input.dataset.activityIndex);
    activityDays[dayIndex][activityIndex][input.dataset.activityField] = input.value;
    updateDayTabCounts();
    if (activityValidationAttempted) updateActivityError();
  });

  activityPanels.addEventListener("click", (event) => {
    const removeButton = event.target.closest("[data-remove-activity-day]");
    if (!removeButton) return;
    const dayIndex = Number(removeButton.dataset.removeActivityDay);
    const activityIndex = Number(removeButton.dataset.removeActivityIndex);
    activityDays[dayIndex].splice(activityIndex, 1);
    renderActivityDays();
    if (activityValidationAttempted) updateActivityError();
  });

  activityAddButton.addEventListener("click", () => {
    if (!getDurationDays()) {
      activityError.textContent = "Enter a valid travel duration before adding day activities.";
      activityError.hidden = false;
      durationInput.focus();
      return;
    }
    activityDays[activeDay].push({ title: "", description: "" });
    renderActivityDays();
    if (activityValidationAttempted) updateActivityError();
  });

  packageForm.querySelector("[data-package-next]").addEventListener("click", () => {
    activityValidationAttempted = true;
    if (!validateActivityPlan()) return;
    updateDateRange();
    if (!packageForm.reportValidity()) return;
    setStep(2);
    packageDialog.querySelector("[data-package-step-panel='2']").scrollTop = 0;
  });

  packageForm.querySelector("[data-package-back]").addEventListener("click", () => {
    stepTwoError.hidden = true;
    setStep(1);
  });

  packageForm.addEventListener("input", () => {
    if (activeStep === 2) {
      stepTwoError.hidden = true;
      saveSuccess.hidden = true;
    }
  });
  packageForm.addEventListener("change", () => {
    if (activeStep === 2) {
      stepTwoError.hidden = true;
      saveSuccess.hidden = true;
    }
  });

  packageForm.addEventListener("submit", (event) => {
    event.preventDefault();
    if (activeStep !== 2) return;

    updateDateRange();
    if (!packageForm.reportValidity()) {
      stepTwoError.textContent =
        "Complete all required fields for the selected package type before saving.";
      stepTwoError.hidden = false;
      return;
    }

    const isCustomPackage = selectedPackageType() === "custom";
    const transportOptionCount = packageForm.querySelectorAll("[id^='custom-transport-heading-']").length;
    const hotelOptionCount = packageForm.querySelectorAll("[id^='custom-hotel-heading-']").length;
    if (isCustomPackage && (transportOptionCount !== 3 || hotelOptionCount !== 3)) {
      stepTwoError.textContent =
        "A custom trip needs exactly three completed transportation options and three completed hotel options.";
      stepTwoError.hidden = false;
      return;
    }

    stepTwoError.hidden = true;
    saveSuccessCopy.textContent = isCustomPackage
      ? "Custom Trip Package validated successfully in this frontend demo. The customer-choice flow is not connected yet, and package data is not persisted."
      : "Standard Package validated successfully in this frontend demo. Package data is not persisted.";
    createCustomVersion.hidden = isCustomPackage;
    saveSuccess.hidden = false;
    showAdminToast(isCustomPackage ? "Custom package validated (frontend demo only)." : "Standard package validated (frontend demo only).");
    saveSuccess.scrollIntoView({ block: "nearest" });
  });

  createCustomVersion.addEventListener("click", () => {
    packageForm.querySelector("[data-package-type][value='custom']").checked = true;
    packageForm.querySelector("[data-package-details='custom']").querySelectorAll("input, select, textarea").forEach((control) => {
      if (control.type === "checkbox" || control.type === "radio") control.checked = false;
      else control.value = "";
    });
    saveSuccess.hidden = true;
    updatePackageDetails();
    setStep(2);
    packageDialog.querySelector("#custom-transport-name-1").focus();
  });

  packageForm.querySelector("[data-package-finish]").addEventListener("click", () => packageDialog.close());

  updateDateRange();
  renderActivityDays();
  setStep(1);
}

document.querySelectorAll("[data-admin-search]").forEach((input) => {
  const scope = input.dataset.adminSearch;
  const rows = Array.from(document.querySelectorAll(scope ? `[${scope}]` : "[data-admin-row]"));
  input.addEventListener("input", () => {
    const query = input.value.trim().toLowerCase();
    rows.forEach((row) => {
      row.hidden = !row.textContent.toLowerCase().includes(query);
    });
  });
});

document.querySelectorAll("[data-admin-dialog-open]").forEach((button) => {
  button.addEventListener("click", () => {
    const dialogId = button.dataset.adminDialogOpen;
    const dialog = document.getElementById(dialogId);
    if (!dialog) return;
    if (dialogId === "package-form" && packageForm) {
      packageForm.dispatchEvent(new CustomEvent("package-form-prepare", { detail: { trigger: button } }));
    }
    const title = button.dataset.dialogTitle;
    if (title) {
      const heading = dialog.querySelector("[data-admin-dialog-title]");
      if (heading) heading.textContent = title;
    }
    if (typeof dialog.showModal === "function") dialog.showModal();
  });
});

document.querySelectorAll("[data-admin-dialog-close]").forEach((button) => {
  button.addEventListener("click", () => button.closest("dialog")?.close());
});

document.querySelectorAll("[data-print-page]").forEach((button) => {
  button.addEventListener("click", () => window.print());
});

document.querySelectorAll(".admin-dialog").forEach((dialog) => {
  dialog.addEventListener("click", (event) => {
    if (event.target === dialog) dialog.close();
  });
});

document.querySelectorAll("[data-admin-delete]").forEach((button) => {
  button.addEventListener("click", () => {
    const target = button.closest("[data-admin-row]") || button.closest(".admin-mini-card");
    const name = button.dataset.adminDelete || "this item";
    if (!window.confirm(`Delete ${name}? This only changes the frontend sample display.`)) return;
    target?.remove();
    showAdminToast(`${name} removed from the frontend preview.`);
  });
});

document.querySelectorAll("[data-admin-demo-form]").forEach((form) => {
  form.addEventListener("submit", (event) => {
    event.preventEvent = true;
    event.preventDefault();
    if (!form.reportValidity()) return;
    const feedback = form.querySelector("[data-admin-feedback]");
    if (feedback) {
      feedback.textContent = "Changes passed validation and are reflected in this frontend preview only.";
    }
    showAdminToast(form.dataset.adminDemoForm || "Changes applied to the frontend preview.");
  });
});

document.querySelectorAll("[data-admin-profile-edit]").forEach((button) => {
  button.addEventListener("click", () => {
    document.querySelectorAll("[data-admin-profile-field]").forEach((field) => { field.disabled = false; });
    document.querySelector("[data-admin-profile-save]")?.removeAttribute("hidden");
    document.querySelector("[data-admin-profile-cancel]")?.removeAttribute("hidden");
  });
});

const adminProfileForm = document.querySelector("[data-admin-profile-form]");
if (adminProfileForm) {
  adminProfileForm.addEventListener("submit", (event) => {
    event.preventDefault();
    if (!adminProfileForm.reportValidity()) return;
    document.querySelectorAll("[data-admin-profile-field]").forEach((field) => { field.disabled = true; });
    document.querySelector("[data-admin-profile-save]")?.setAttribute("hidden", "");
    document.querySelector("[data-admin-profile-cancel]")?.setAttribute("hidden", "");
    showAdminToast("Profile changes updated in this frontend preview.");
  });
  adminProfileForm.addEventListener("reset", () => {
    window.setTimeout(() => {
      document.querySelectorAll("[data-admin-profile-field]").forEach((field) => { field.disabled = true; });
      document.querySelector("[data-admin-profile-save]")?.setAttribute("hidden", "");
      document.querySelector("[data-admin-profile-cancel]")?.setAttribute("hidden", "");
    }, 0);
  });
}

document.querySelectorAll("[data-admin-password-toggle]").forEach((button) => {
  button.addEventListener("click", () => {
    const input = button.parentElement.querySelector("input");
    const visible = input.type === "text";
    input.type = visible ? "password" : "text";
    button.textContent = visible ? "Show" : "Hide";
    button.setAttribute("aria-pressed", String(!visible));
  });
});

const adminPasswordForm = document.querySelector("[data-password-confirm]");
if (adminPasswordForm) {
  const newPassword = adminPasswordForm.querySelector("[data-admin-new-password]");
  const confirmPassword = adminPasswordForm.querySelector("[data-admin-confirm-password]");
  const validateMatch = () => {
    confirmPassword.setCustomValidity(
      confirmPassword.value && confirmPassword.value !== newPassword.value
        ? "Passwords do not match."
        : ""
    );
  };
  newPassword.addEventListener("input", validateMatch);
  confirmPassword.addEventListener("input", validateMatch);
  adminPasswordForm.addEventListener("submit", () => validateMatch());
}

// Marketer view-only lists and itinerary navigation
const marketerRows = Array.from(document.querySelectorAll("[data-marketer-row]"));
if (marketerRows.length) {
  const search = document.querySelector("[data-marketer-search]");
  const filters = Array.from(document.querySelectorAll("[data-marketer-filter]"));
  const emptyRow = document.querySelector("[data-marketer-empty]");
  const applyMarketerFilters = () => {
    const query = search ? search.value.trim().toLowerCase() : "";
    let visibleCount = 0;
    marketerRows.forEach((row) => {
      const matchesSearch = row.textContent.toLowerCase().includes(query);
      const matchesFilters = filters.every((filter) => {
        const selected = filter.value;
        const field = filter.dataset.marketerFilter;
        return !selected || row.dataset[field] === selected;
      });
      row.hidden = !(matchesSearch && matchesFilters);
      if (!row.hidden) visibleCount += 1;
    });
    if (emptyRow) emptyRow.hidden = visibleCount > 0;
  };
  if (search) search.addEventListener("input", applyMarketerFilters);
  filters.forEach((filter) => filter.addEventListener("change", applyMarketerFilters));
  applyMarketerFilters();
}

document.querySelectorAll("[data-itinerary-tab]").forEach((tab) => {
  tab.addEventListener("click", () => {
    const itinerary = tab.closest(".admin-panel");
    if (!itinerary) return;
    const target = tab.dataset.itineraryTab;
    itinerary.querySelectorAll("[data-itinerary-tab]").forEach((item) => {
      const active = item === tab;
      item.classList.toggle("is-active", active);
      item.setAttribute("aria-selected", String(active));
    });
    itinerary.querySelectorAll("[data-itinerary-panel]").forEach((panel) => {
      panel.hidden = panel.dataset.itineraryPanel !== target;
    });
  });
});

document.querySelectorAll("[data-itinerary-choice]").forEach((choice) => {
  choice.addEventListener("click", (event) => {
    event.preventDefault();
    const targetId = choice.getAttribute("href").slice(1);
    document.querySelectorAll("[data-itinerary-choice]").forEach((item) => {
      item.classList.toggle("is-active", item === choice);
    });
    document.querySelectorAll("#island-itinerary, #wild-itinerary").forEach((itinerary) => {
      itinerary.hidden = itinerary.id !== targetId;
    });
  });
});

