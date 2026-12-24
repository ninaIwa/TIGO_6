<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#071A2F">
  <meta name="description" content="Discover remarkable destinations and thoughtfully curated journeys with TIGO Travel & Tours.">
  <title>TIGO — Journeys Beyond the Ordinary</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  
  <script src="${pageContext.request.contextPath}/assets/js/js.js" defer></script>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
  <header class="site-header">
    <nav class="navigation page-gutter" aria-label="Main navigation">
      <a class="brand" href="${pageContext.request.contextPath}/index.jsp" aria-label="TIGO Travel and Tours home">
        <span class="brand-mark" aria-hidden="true">T</span>
        <span class="brand-copy">
          <span class="brand-name">TIGO</span>
          <span class="brand-caption">TRAVEL &amp; TOURS</span>
        </span>
      </a>

      <button class="menu-toggle" type="button" aria-expanded="false" aria-controls="primary-menu" aria-label="Open navigation menu">
        <span></span><span></span>
      </button>

      <div class="navigation-menu" id="primary-menu">
        <a class="navigation-link" href="${pageContext.request.contextPath}/index.jsp">Home</a>
        <a class="navigation-link" href="#packages">Packages</a>
        <a class="navigation-link" href="#reviews">Reviews</a>
        <div class="navigation-actions">
          <a class="login-link" href="${pageContext.request.contextPath}/LOGIN/LoginForm.jsp">Login</a>
          <a class="button button-small button-gold" href="${pageContext.request.contextPath}/REGISTER/RegisterForm.jsp">Sign Up</a>
        </div>
      </div>
    </nav>
  </header>

  <main>
    <section class="hero" id="home" aria-labelledby="hero-title">
      <div class="hero-image" role="img" aria-label="Moonlit storm clouds rolling over a deep blue ocean"></div>
      <div class="hero-shade"></div>
      <div class="hero-grain" aria-hidden="true"></div>
      <div class="hero-content page-gutter">
        <p class="eyebrow hero-eyebrow"><span class="eyebrow-line"></span> Beyond the ordinary</p>
        <h1 id="hero-title">Where the<br>Wild Meets <em>Wonder.</em></h1>
        <p class="hero-description">Discover remarkable destinations, explore curated travel packages, and create unforgettable journeys with TIGO.</p>
        <div class="hero-actions">
          <a class="button button-gold" href="#packages">Explore Packages <span aria-hidden="true">↗</span></a>
          <a class="button button-outline" href="${pageContext.request.contextPath}/REGISTER/RegisterForm.jsp">Start Your Journey</a>
        </div>
        <div class="hero-footnote">
          <span>Curated with care. Remembered forever.</span>
          <span class="hero-coordinate">04° 12′ N &nbsp;·&nbsp; 102° 15′ E</span>
        </div>
      </div>
      <a class="scroll-cue" href="#packages" aria-label="Scroll to featured journeys">
        <span>Scroll to discover</span>
        <span class="scroll-line" aria-hidden="true"></span>
      </a>
      <span class="hero-index" aria-hidden="true">01 <i></i> 04</span>
    </section>

    <section class="packages-section section-pad" id="packages" aria-labelledby="packages-title">
      <div class="section-heading page-gutter">
        <div>
          <p class="eyebrow eyebrow-dark"><span class="eyebrow-line"></span> The TIGO collection</p>
          <h2 id="packages-title">Journeys Worth<br><em>Remembering</em></h2>
        </div>
        <div class="section-intro">
          <p>Explore destinations that leave a lasting impression.</p>
          <a class="text-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp">View all journeys <span aria-hidden="true">↗</span></a>
        </div>
      </div>

      <div class="package-grid page-gutter">
        <article class="package-card package-card-featured">
          <a class="package-image-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp" aria-label="View details for Langkawi, Island of legends">
            <img class="package-image" src="https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&amp;fit=crop&amp;w=1200&amp;q=85" alt="Dramatic blue waves meeting the shore at Langkawi" loading="lazy">
            <span class="image-number">01 / 04</span>
          </a>
          <div class="package-info">
            <div class="package-location"><span class="location-dot"></span> Kedah, Malaysia</div>
            <h3>Island of Legends</h3>
            <div class="package-meta"><span>4 days · 3 nights</span><span class="package-price">From <strong>RM 1,280</strong></span></div>
            <a class="package-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp">View details <span aria-hidden="true">↗</span></a>
          </div>
        </article>

        <article class="package-card">
          <a class="package-image-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp" aria-label="View details for Sabah, At the edge of the wild">
            <img class="package-image" src="https://images.unsplash.com/photo-1516026672322-bc52d61a55d5?auto=format&amp;fit=crop&amp;w=1000&amp;q=85" alt="Misty mountain peaks rising above Sabah's rainforest" loading="lazy">
            <span class="image-number">02 / 04</span>
          </a>
          <div class="package-info">
            <div class="package-location"><span class="location-dot"></span> Sabah, Malaysia</div>
            <h3>At the Edge of the Wild</h3>
            <div class="package-meta"><span>5 days · 4 nights</span><span class="package-price">From <strong>RM 2,450</strong></span></div>
            <a class="package-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp">View details <span aria-hidden="true">↗</span></a>
          </div>
        </article>

        <article class="package-card">
          <a class="package-image-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp" aria-label="View details for Cameron Highlands, A quieter kind of wild">
            <img class="package-image" src="https://images.unsplash.com/photo-1511497584788-876760111969?auto=format&amp;fit=crop&amp;w=1000&amp;q=85" alt="A tranquil evergreen forest veiled in highland mist" loading="lazy">
            <span class="image-number">03 / 04</span>
          </a>
          <div class="package-info">
            <div class="package-location"><span class="location-dot"></span> Pahang, Malaysia</div>
            <h3>A Quieter Kind of Wild</h3>
            <div class="package-meta"><span>3 days · 2 nights</span><span class="package-price">From <strong>RM 890</strong></span></div>
            <a class="package-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp">View details <span aria-hidden="true">↗</span></a>
          </div>
        </article>

        <article class="package-card">
          <a class="package-image-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp" aria-label="View details for Terengganu, Where the tide turns">
            <img class="package-image" src="https://images.unsplash.com/photo-1506953823976-52e1fdc0149a?auto=format&amp;fit=crop&amp;w=1000&amp;q=85" alt="A quiet tropical coastline under a moody open sky" loading="lazy">
            <span class="image-number">04 / 04</span>
          </a>
          <div class="package-info">
            <div class="package-location"><span class="location-dot"></span> Terengganu, Malaysia</div>
            <h3>Where the Tide Turns</h3>
            <div class="package-meta"><span>4 days · 3 nights</span><span class="package-price">From <strong>RM 1,590</strong></span></div>
            <a class="package-link" href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp">View details <span aria-hidden="true">↗</span></a>
          </div>
        </article>
      </div>
      <div class="package-bottom page-gutter">
        <span>01 — 04 <span class="muted-count">/ A few places we love</span></span>
        <span class="gold-rule" aria-hidden="true"></span>
      </div>
    </section>

    <section class="confidence-section section-pad" aria-labelledby="confidence-title">
      <div class="confidence-top page-gutter">
        <p class="eyebrow"><span class="eyebrow-line"></span> The way we travel</p>
        <span class="section-mark" aria-hidden="true">T.</span>
      </div>
      <div class="confidence-heading page-gutter">
        <h2 id="confidence-title">Travel with<br><em>Confidence.</em></h2>
        <p>For the moments that stay with you, every detail matters. We bring the considered touch of a travel specialist to every step of your journey.</p>
      </div>
      <div class="feature-grid page-gutter">
        <article class="feature-card">
          <span class="feature-number">01</span>
          <span class="feature-icon" aria-hidden="true">
            <svg viewBox="0 0 48 48" fill="none"><path d="M24 5 41 13v11c0 11-7.5 17-17 20C14.5 41 7 35 7 24V13l17-8Z" stroke="currentColor" stroke-width="1.5"/><path d="m16 24 5 5 11-12" stroke="currentColor" stroke-width="1.5"/></svg>
          </span>
          <h3>Carefully Curated<br>Journeys</h3>
          <p>Local knowledge and thoughtful details make each itinerary feel entirely your own.</p>
        </article>
        <article class="feature-card">
          <span class="feature-number">02</span>
          <span class="feature-icon" aria-hidden="true">
            <svg viewBox="0 0 48 48" fill="none"><rect x="7" y="11" width="34" height="29" rx="2" stroke="currentColor" stroke-width="1.5"/><path d="M16 7v8m16-8v8M7 20h34m-24 8h6m-6 6h12" stroke="currentColor" stroke-width="1.5"/></svg>
          </span>
          <h3>Seamless Booking<br>Experience</h3>
          <p>From first look to final confirmation, we make planning feel refreshingly simple.</p>
        </article>
        <article class="feature-card">
          <span class="feature-number">03</span>
          <span class="feature-icon" aria-hidden="true">
            <svg viewBox="0 0 48 48" fill="none"><path d="M6 33c5-7 10-7 15 0s10 7 15 0 7-5 8-4M6 24c5-7 10-7 15 0s10 7 15 0 7-5 8-4M6 15c5-7 10-7 15 0s10 7 15 0 7-5 8-4" stroke="currentColor" stroke-width="1.5"/><path d="m24 5 2 4 4 1-4 2-2 4-2-4-4-2 4-1 2-4Z" fill="currentColor"/></svg>
          </span>
          <h3>Memorable Travel<br>Experiences</h3>
          <p>Come home with more than photographs: stories, connection and a fresh perspective.</p>
        </article>
      </div>
    </section>

    <section class="inspiration-section section-pad" aria-labelledby="inspiration-title">
      <div class="inspiration-header page-gutter">
        <div>
          <p class="eyebrow eyebrow-dark"><span class="eyebrow-line"></span> A note from the coast</p>
          <h2 id="inspiration-title">Let the Ocean<br><em>Lead You.</em></h2>
        </div>
        <p class="inspiration-aside">Somewhere beyond the familiar, the horizon opens. Take the road that follows the water.</p>
      </div>
      <div class="inspiration-layout page-gutter">
        <figure class="inspiration-photo">
          <img src="https://images.unsplash.com/photo-1518837695005-2083093ee35b?auto=format&amp;fit=crop&amp;w=1800&amp;q=90" alt="Powerful deep-blue ocean waves beneath a clouded sky" loading="lazy">
          <figcaption><span>THE OPEN WATER</span><span>01 / FIELD NOTES</span></figcaption>
        </figure>
        <aside class="inspiration-note">
          <span class="note-ornament" aria-hidden="true">✳</span>
          <p class="note-label">A slower kind of escape</p>
          <p class="note-copy">There is a certain clarity that comes with the sea. The wind has a way of quieting the noise and reminding us how good it feels to simply go.</p>
          <a class="text-link" href="#packages">Find your horizon <span aria-hidden="true">↗</span></a>
          <span class="note-index">TRAVEL, AT ITS MOST HUMAN</span>
        </aside>
      </div>
    </section>

    <section class="reviews-section section-pad" id="reviews" aria-labelledby="reviews-title">
      <div class="reviews-heading page-gutter">
        <div>
          <p class="eyebrow eyebrow-dark"><span class="eyebrow-line"></span> Notes from the journey</p>
          <h2 id="reviews-title">Stories from<br>Our <em>Travellers.</em></h2>
        </div>
        <p>Every journey leaves something behind. These are a few of the stories our travellers brought home.</p>
      </div>
      <div class="review-grid page-gutter">
        <article class="review-card">
          <div class="review-stars" aria-label="5 out of 5 stars">★★★★★</div>
          <blockquote>“The kind of trip that makes you forget to check your phone. Sabah felt completely wild, and every detail was taken care of.”</blockquote>
          <div class="review-author"><span class="author-monogram">NA</span><span><strong>Nur Aisyah</strong><small>Sabah · October 2025</small></span></div>
        </article>
        <article class="review-card review-card-featured">
          <div class="review-stars" aria-label="5 out of 5 stars">★★★★★</div>
          <blockquote>“We came for the sea and stayed for the quiet. TIGO found the version of Langkawi we didn’t know we were looking for.”</blockquote>
          <div class="review-author"><span class="author-monogram">RM</span><span><strong>Ravi &amp; Meera</strong><small>Langkawi · August 2025</small></span></div>
        </article>
        <article class="review-card">
          <div class="review-stars" aria-label="5 out of 5 stars">★★★★★</div>
          <blockquote>“A slower pace, cool air, and the loveliest places to wake up. It was exactly the reset we needed.”</blockquote>
          <div class="review-author"><span class="author-monogram">FH</span><span><strong>Farah Hassan</strong><small>Cameron Highlands · June 2025</small></span></div>
        </article>
      </div>
      <div class="review-end page-gutter"><span>TRAVEL WELL. COME BACK DIFFERENT.</span><span class="review-end-line"></span><span>— TIGO JOURNAL</span></div>
    </section>

    <section class="closing-banner" aria-labelledby="closing-title">
      <img src="https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&amp;fit=crop&amp;w=1800&amp;q=85" alt="" loading="lazy">
      <div class="closing-overlay"></div>
      <div class="closing-content">
        <p class="eyebrow"><span class="eyebrow-line"></span> Your next story starts here</p>
        <h2 id="closing-title">Go where the<br><em>water takes you.</em></h2>
        <a class="button button-gold" href="${pageContext.request.contextPath}/REGISTER/RegisterForm.jsp">Begin your journey <span aria-hidden="true">↗</span></a>
      </div>
    </section>
  </main>

  <footer class="site-footer">
    <div class="footer-main page-gutter">
      <div class="footer-brand-column">
        <a class="brand footer-brand" href="${pageContext.request.contextPath}/index.jsp" aria-label="TIGO Travel and Tours home">
          <span class="brand-mark" aria-hidden="true">T</span>
          <span class="brand-copy"><span class="brand-name">TIGO</span><span class="brand-caption">TRAVEL &amp; TOURS</span></span>
        </a>
        <p>Thoughtful journeys for those who feel most at home a little further away.</p>
      </div>
      <div class="footer-column">
        <h2>Explore</h2>
        <a href="#packages">Our packages</a>
        <a href="#reviews">Traveller stories</a>
        <a href="#home">Our philosophy</a>
      </div>
      <div class="footer-column">
        <h2>Your account</h2>
        <a href="${pageContext.request.contextPath}/LOGIN/LoginForm.jsp">Login</a>
        <a href="${pageContext.request.contextPath}/REGISTER/RegisterForm.jsp">Create an account</a>
        <a href="${pageContext.request.contextPath}/BOOKING/standardbookingForm.jsp">Plan a journey</a>
        <h2>Preview a workspace</h2>
        <a href="${pageContext.request.contextPath}/window/admin_window.jsp">Admin window</a>
        <a href="${pageContext.request.contextPath}/window/customer_window.jsp">Customer window</a>
        <a href="${pageContext.request.contextPath}/window/marketer_window.jsp">Marketer window</a>
      </div>
      <div class="footer-column footer-contact">
        <h2>Get in touch</h2>
        <a href="mailto:hello@tigotravel.com">hello@tigotravel.com</a>
        <a href="tel:+60321810000">+60 3 2181 0000</a>
        <span>Kuala Lumpur, Malaysia</span>
      </div>
    </div>
    <div class="footer-bottom page-gutter">
      <span>© 2026 TIGO Travel &amp; Tours</span>
      <span>Made for the love of elsewhere.</span>
      <a href="#home">Back to top ↑</a>
    </div>
  </footer>
</body>
</html>
