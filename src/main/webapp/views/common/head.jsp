<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="ctx" content="${pageContext.request.contextPath}">
    <title><c:out value="${pageTitle != null ? pageTitle : 'FashionStore'}"/></title>
    <meta name="description" content="${pageDescription != null ? pageDescription : 'Premium fashion for every style.'}">

    <!-- Preconnect fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>

    <!-- Design System CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">

    <!-- Page-specific CSS -->
    <c:if test="${not empty extraCss}">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/${extraCss}">
    </c:if>
</head>
<body>

<!-- Flash message carrier for JS toast -->
<c:if test="${not empty sessionScope.success}">
    <div data-flash data-type="success" data-message="${sessionScope.success}" style="display:none"></div>
    <c:remove var="success" scope="session"/>
</c:if>
<c:if test="${not empty sessionScope.error}">
    <div data-flash data-type="error" data-message="${sessionScope.error}" style="display:none"></div>
    <c:remove var="error" scope="session"/>
</c:if>

<!-- Toast Container -->
<div id="toast-container"></div>
