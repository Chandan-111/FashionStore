$base = "c:\Users\Chandan\eclipse-workspace\FashionStore"

# Directories
$dirs = @(
    "src\main\java\com\fashionstore\controller\auth",
    "src\main\java\com\fashionstore\controller\user",
    "src\main\java\com\fashionstore\controller\admin",
    "src\main\java\com\fashionstore\dao",
    "src\main\java\com\fashionstore\daoimpl",
    "src\main\java\com\fashionstore\model",
    "src\main\java\com\fashionstore\util",
    "src\main\java\com\fashionstore\filter",
    "src\main\resources",
    "src\main\webapp\assets\css",
    "src\main\webapp\assets\js",
    "src\main\webapp\assets\images",
    "src\main\webapp\assets\uploads",
    "src\main\webapp\views\auth",
    "src\main\webapp\views\user",
    "src\main\webapp\views\admin",
    "src\main\webapp\views\common",
    "src\main\webapp\views\error",
    "src\main\webapp\WEB-INF",
    "src\test"
)

foreach ($dir in $dirs) {
    $path = Join-Path $base $dir
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Force -Path $path | Out-Null
    }
}

# Files
$files = @(
    "src\main\java\com\fashionstore\controller\auth\LoginServlet.java",
    "src\main\java\com\fashionstore\controller\auth\RegisterServlet.java",
    "src\main\java\com\fashionstore\controller\auth\LogoutServlet.java",
    "src\main\java\com\fashionstore\controller\user\HomeServlet.java",
    "src\main\java\com\fashionstore\controller\user\ProductServlet.java",
    "src\main\java\com\fashionstore\controller\user\CartServlet.java",
    "src\main\java\com\fashionstore\controller\user\WishlistServlet.java",
    "src\main\java\com\fashionstore\controller\user\CheckoutServlet.java",
    "src\main\java\com\fashionstore\controller\user\OrderServlet.java",
    "src\main\java\com\fashionstore\controller\user\ProfileServlet.java",
    "src\main\java\com\fashionstore\controller\admin\AdminDashboardServlet.java",
    "src\main\java\com\fashionstore\controller\admin\ManageProductServlet.java",
    "src\main\java\com\fashionstore\controller\admin\ManageOrderServlet.java",
    "src\main\java\com\fashionstore\dao\UserDAO.java",
    "src\main\java\com\fashionstore\dao\ProductDAO.java",
    "src\main\java\com\fashionstore\dao\CartDAO.java",
    "src\main\java\com\fashionstore\dao\WishlistDAO.java",
    "src\main\java\com\fashionstore\dao\OrderDAO.java",
    "src\main\java\com\fashionstore\dao\CategoryDAO.java",
    "src\main\java\com\fashionstore\dao\AddressDAO.java",
    "src\main\java\com\fashionstore\dao\ProductVariantDAO.java",
    "src\main\java\com\fashionstore\daoimpl\UserDAOImpl.java",
    "src\main\java\com\fashionstore\daoimpl\ProductDAOImpl.java",
    "src\main\java\com\fashionstore\daoimpl\CartDAOImpl.java",
    "src\main\java\com\fashionstore\daoimpl\WishlistDAOImpl.java",
    "src\main\java\com\fashionstore\daoimpl\OrderDAOImpl.java",
    "src\main\java\com\fashionstore\daoimpl\CategoryDAOImpl.java",
    "src\main\java\com\fashionstore\daoimpl\AddressDAOImpl.java",
    "src\main\java\com\fashionstore\daoimpl\ProductVariantDAOImpl.java",
    "src\main\java\com\fashionstore\model\User.java",
    "src\main\java\com\fashionstore\model\Address.java",
    "src\main\java\com\fashionstore\model\Category.java",
    "src\main\java\com\fashionstore\model\Product.java",
    "src\main\java\com\fashionstore\model\ProductImage.java",
    "src\main\java\com\fashionstore\model\ProductVariant.java",
    "src\main\java\com\fashionstore\model\Size.java",
    "src\main\java\com\fashionstore\model\Color.java",
    "src\main\java\com\fashionstore\model\Cart.java",
    "src\main\java\com\fashionstore\model\Wishlist.java",
    "src\main\java\com\fashionstore\model\Order.java",
    "src\main\java\com\fashionstore\model\OrderItem.java",
    "src\main\java\com\fashionstore\model\OrderStatusHistory.java",
    "src\main\java\com\fashionstore\util\DBConnection.java",
    "src\main\java\com\fashionstore\util\PasswordUtil.java",
    "src\main\java\com\fashionstore\util\SessionUtil.java",
    "src\main\java\com\fashionstore\util\ValidationUtil.java",
    "src\main\java\com\fashionstore\filter\AuthFilter.java",
    "src\main\java\com\fashionstore\filter\AdminFilter.java",
    "src\main\resources\db.properties",
    "src\main\webapp\assets\css\style.css",
    "src\main\webapp\assets\css\home.css",
    "src\main\webapp\assets\css\auth.css",
    "src\main\webapp\assets\css\product.css",
    "src\main\webapp\assets\css\cart.css",
    "src\main\webapp\assets\css\admin.css",
    "src\main\webapp\assets\js\app.js",
    "src\main\webapp\assets\js\cart.js",
    "src\main\webapp\assets\js\validation.js",
    "src\main\webapp\assets\js\search.js",
    "src\main\webapp\views\auth\login.jsp",
    "src\main\webapp\views\auth\register.jsp",
    "src\main\webapp\views\user\home.jsp",
    "src\main\webapp\views\user\product-details.jsp",
    "src\main\webapp\views\user\cart.jsp",
    "src\main\webapp\views\user\wishlist.jsp",
    "src\main\webapp\views\user\checkout.jsp",
    "src\main\webapp\views\user\orders.jsp",
    "src\main\webapp\views\user\order-details.jsp",
    "src\main\webapp\views\user\profile.jsp",
    "src\main\webapp\views\admin\dashboard.jsp",
    "src\main\webapp\views\admin\manage-products.jsp",
    "src\main\webapp\views\admin\product-form.jsp",
    "src\main\webapp\views\admin\manage-orders.jsp",
    "src\main\webapp\views\common\navbar.jsp",
    "src\main\webapp\views\common\footer.jsp",
    "src\main\webapp\views\common\sidebar.jsp",
    "src\main\webapp\views\error\404.jsp",
    "src\main\webapp\views\error\500.jsp",
    "src\main\webapp\WEB-INF\web.xml",
    "src\main\webapp\index.jsp"
)

foreach ($file in $files) {
    $path = Join-Path $base $file
    if (-not (Test-Path $path)) {
        New-Item -ItemType File -Force -Path $path | Out-Null
    }
}
