<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Internal Server Error — FashionStore</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <style>
        .error-page {
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            background: var(--off-white);
        }
        .error-content {
            flex: 1;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 80px 24px;
            text-align: center;
            position: relative;
            overflow: hidden;
        }
        .error-bg-text {
            position: absolute;
            font-family: var(--font-heading);
            font-size: clamp(200px, 40vw, 600px);
            font-weight: 800;
            color: var(--error-bg);
            opacity: 0.5;
            z-index: 0;
            user-select: none;
            pointer-events: none;
            line-height: 1;
        }
        .error-main {
            position: relative;
            z-index: 1;
        }
        .error-title {
            font-size: clamp(32px, 5vw, 48px);
            margin-bottom: 16px;
            color: var(--black);
        }
        .error-text {
            font-size: 18px;
            color: var(--text-secondary);
            max-width: 520px;
            margin: 0 auto 40px;
            line-height: 1.6;
        }
        .error-actions {
            display: flex;
            gap: 16px;
            justify-content: center;
            flex-wrap: wrap;
        }
    </style>
</head>
<body class="error-page">
    <nav class="navbar">
        <div class="container">
            <div class="navbar__inner">
                <a href="${pageContext.request.contextPath}/" class="navbar__logo">FASHIONSTORE</a>
            </div>
        </div>
    </nav>

    <div class="error-content">
        <div class="error-bg-text">500</div>
        
        <div class="error-main">
            <h1 class="error-title">Technical Glitch.</h1>
            <p class="error-text">
                Something went wrong on our end. Our curators are notified and are working to restore the experience. Please try again shortly.
            </p>
            <div class="error-actions">
                <a href="${pageContext.request.contextPath}/" class="btn btn--primary btn--lg">Back to Home</a>
                <a href="javascript:location.reload()" class="btn btn--outline btn--lg">Reload Page</a>
            </div>
        </div>
    </div>

    <footer class="footer" style="margin-top: 0;">
        <div class="container">
            <div class="footer__bottom">
                <p>&copy; 2026 FASHIONSTORE. ALL RIGHTS RESERVED.</p>
            </div>
        </div>
    </footer>

    <script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
