/**
 * ============================================
 * JAVASCRIPT CHO TRANG CHI TIẾT SẢN PHẨM
 * ============================================
 */

/**
 * PHẦN 1: CHỨC NĂNG ĐÁNH GIÁ SAO
 * Tạo giao diện chọn sao thay thế cho select dropdown
 */
(function () {
    // Tạo container chứa các sao
    var starContainer = document.createElement('div');
    starContainer.className = 'star-rating';
    
    // Tạo 5 sao
    for (var i = 1; i <= 5; i++) {
        var span = document.createElement('span');
        span.className = 'star';
        span.dataset.value = i;
        span.textContent = '★';
        starContainer.appendChild(span);
    }

    // Ẩn select gốc và thay thế bằng star rating
    var select = document.querySelector('.review-form select[name="rating"]');
    if (!select) return;
    select.style.display = 'none';
    select.parentNode.insertBefore(starContainer, select);

    /**
     * Cập nhật trạng thái hiển thị của các sao
     * @param {number} value - Số sao được chọn (1-5)
     */
    function setStars(value) {
        var stars = starContainer.querySelectorAll('.star');
        stars.forEach(function (s) {
            s.classList.toggle('active', Number(s.dataset.value) <= value);
        });
    }

    // Khởi tạo với giá trị mặc định
    setStars(Number(select.value) || 5);

    // Xử lý click vào sao
    starContainer.addEventListener('click', function (e) {
        if (!e.target.classList.contains('star')) return;
        var val = Number(e.target.dataset.value);
        select.value = String(val);
        setStars(val);
    });
})();

/**
 * PHẦN 2: LỌC ĐÁNH GIÁ THEO SỐ SAO
 * Cho phép người dùng lọc đánh giá theo số sao (1-5 hoặc tất cả)
 */
(function () {
    var buttons = document.querySelectorAll('.review-filter-btn');
    var items = document.querySelectorAll('.comment-item');
    if (!buttons.length || !items.length) return;

    buttons.forEach(function (btn) {
        btn.addEventListener('click', function () {
            // Lấy số sao cần lọc (0 = tất cả)
            var star = Number(btn.getAttribute('data-star') || '0');
            
            // Cập nhật trạng thái active của các nút
            buttons.forEach(function (b) { 
                b.classList.toggle('active', b === btn); 
            });
            
            // Hiển thị/ẩn các đánh giá theo số sao
            items.forEach(function (it) {
                var rating = Number(it.getAttribute('data-rating') || '0');
                if (star === 0 || rating === star) {
                    it.style.display = ''; // Hiển thị
                } else {
                    it.style.display = 'none'; // Ẩn
                }
            });
        });
    });
})();

/**
 * PHẦN 3: MODAL ĐÁNH GIÁ SẢN PHẨM
 * Xử lý mở/đóng modal form đánh giá
 */
(function () {
    var modal = document.getElementById('reviewModal');
    var triggers = document.querySelectorAll('[data-open-review]');
    var closeBtn = document.getElementById('closeReviewModal');
    if (!modal || !triggers.length) return;

    /**
     * Mở modal đánh giá
     * - Copy nội dung từ ô bình luận nhanh (nếu có)
     * - Focus vào textarea
     */
    function openModal() {
        modal.classList.add('show');
        var textarea = document.getElementById('reviewComment');
        var quick = document.getElementById('quickCommentInput');
        
        // Copy nội dung từ ô bình luận nhanh
        if (textarea && quick && quick.value) {
            textarea.value = quick.value;
        }
        
        // Focus vào textarea sau 200ms
        if (textarea) {
            setTimeout(function () { textarea.focus(); }, 200);
        }
    }

    /**
     * Đóng modal và reset form
     * - Ẩn modal
     * - Reset file input và preview ảnh
     */
    function closeModal() {
        modal.classList.remove('show');
        
        // Reset preview ảnh
        var fileInput = document.getElementById('reviewImageFile');
        var preview = document.getElementById('reviewImagePreview');
        var previewImg = document.getElementById('reviewPreviewImg');
        if (fileInput) fileInput.value = '';
        if (preview) preview.style.display = 'none';
        if (previewImg) previewImg.src = '';
    }

    // Gắn event listeners
    triggers.forEach(function (btn) {
        btn.addEventListener('click', openModal);
    });
    if (closeBtn) {
        closeBtn.addEventListener('click', closeModal);
    }
    // Đóng modal khi click ra ngoài
    modal.addEventListener('click', function (e) {
        if (e.target === modal) {
            closeModal();
        }
    });
})();

/**
 * PHẦN 4: ĐẾM SỐ KÝ TỰ
 * Hiển thị số ký tự đã nhập / số ký tự tối đa
 */

// Đếm ký tự cho form đánh giá chi tiết
(function () {
    var textarea = document.getElementById('reviewComment');
    var counter = document.getElementById('reviewCharCount');
    if (!textarea || !counter) return;
    var max = Number(textarea.getAttribute('maxlength') || '3000');

    function update() {
        var len = textarea.value.length;
        counter.textContent = len + '/' + max;
    }

    textarea.addEventListener('input', update);
    update(); // Cập nhật lần đầu
})();

// Đếm ký tự cho ô bình luận nhanh
(function () {
    var input = document.getElementById('quickCommentInput');
    var counter = document.getElementById('quickCommentCount');
    if (!input || !counter) return;
    var max = Number(input.getAttribute('maxlength') || '3000');
    
    function update() {
        var len = input.value.length;
        counter.textContent = len + '/' + max;
    }
    
    input.addEventListener('input', update);
    update(); // Cập nhật lần đầu
})();

/**
 * PHẦN 5: PREVIEW ẢNH KHI CHỌN FILE
 * Hiển thị preview ảnh ngay khi người dùng chọn file
 * Sử dụng event delegation để hoạt động với dynamic elements
 */
document.addEventListener('change', function(e) {
    // Chỉ xử lý khi chọn file ảnh trong form đánh giá
    if (e.target && e.target.id === 'reviewImageFile') {
        var fileInput = e.target;
        var preview = document.getElementById('reviewImagePreview');
        var previewImg = document.getElementById('reviewPreviewImg');
        
        if (!preview || !previewImg) return;
        
        var file = fileInput.files[0];
        if (file) {
            // Kiểm tra loại file phải là ảnh
            if (!file.type.match('image.*')) {
                alert('Vui lòng chọn file ảnh!');
                fileInput.value = '';
                return;
            }
            
            // Đọc file và hiển thị preview
            var reader = new FileReader();
            reader.onload = function(event) {
                previewImg.src = event.target.result;
                preview.style.display = 'block';
            };
            reader.onerror = function() {
                alert('Lỗi khi đọc file!');
                preview.style.display = 'none';
            };
            reader.readAsDataURL(file);
        } else {
            // Ẩn preview nếu không có file
            preview.style.display = 'none';
            previewImg.src = '';
        }
    }
});

/**
 * PHẦN 6: HỘP TRẢ LỜI BÌNH LUẬN
 * Hiển thị form trả lời khi click nút "Trả lời" của bình luận
 */
(function () {
    var replyBox = document.getElementById('replyBox');
    var replyParentId = document.getElementById('replyParentId');
    var replyLabel = document.getElementById('replyToLabel');
    var replyInput = document.getElementById('replyContentInput');
    var replyCount = document.getElementById('replyCommentCount');
    if (!replyBox || !replyParentId || !replyLabel || !replyInput || !replyCount) return;

    /**
     * Cập nhật số ký tự đã nhập
     */
    function updateCount() {
        var max = Number(replyInput.getAttribute('maxlength') || '3000');
        replyCount.textContent = (replyInput.value.length || 0) + '/' + max;
    }
    replyInput.addEventListener('input', updateCount);
    updateCount();

    // Xử lý click nút "Trả lời" của bình luận
    document.addEventListener('click', function (e) {
        var btn = e.target.closest && e.target.closest('.comment-reply-btn');
        // Bỏ qua nút trả lời đánh giá
        if (!btn || btn.classList.contains('review-reply-btn')) return;
        
        var commentId = btn.getAttribute('data-comment-id');
        var username = btn.getAttribute('data-username') || 'Người dùng';
        
        // Validate commentId
        if (!commentId || commentId === '0') return;
        
        // Cập nhật form trả lời
        replyParentId.value = commentId;
        replyLabel.textContent = 'Đang trả lời: ' + username;
        
        // Di chuyển form đến vị trí phù hợp
        var commentItem = btn.closest('.comment-item');
        if (commentItem && replyBox.parentNode !== commentItem) {
            commentItem.after(replyBox);
        }
        
        // Hiển thị form và focus vào input
        replyBox.style.display = 'block';
        replyInput.focus();
    });
})();

/**
 * PHẦN 7: HỘP TRẢ LỜI ĐÁNH GIÁ
 * Hiển thị form trả lời khi click nút "Trả lời" của đánh giá
 */
(function () {
    var replyReviewBox = document.getElementById('replyReviewBox');
    var replyReviewParentId = document.getElementById('replyReviewParentId');
    var replyReviewLabel = document.getElementById('replyReviewToLabel');
    var replyReviewInput = document.getElementById('replyReviewContentInput');
    var replyReviewCount = document.getElementById('replyReviewCount');
    if (!replyReviewBox || !replyReviewParentId || !replyReviewLabel || !replyReviewInput || !replyReviewCount) return;

    /**
     * Cập nhật số ký tự đã nhập
     */
    function updateCount() {
        var max = Number(replyReviewInput.getAttribute('maxlength') || '3000');
        replyReviewCount.textContent = (replyReviewInput.value.length || 0) + '/' + max;
    }
    replyReviewInput.addEventListener('input', updateCount);
    updateCount();

    // Xử lý click nút "Trả lời" của đánh giá
    document.addEventListener('click', function (e) {
        var btn = e.target.closest && e.target.closest('.review-reply-btn');
        if (!btn) return;
        
        var reviewId = btn.getAttribute('data-review-id');
        var username = btn.getAttribute('data-username') || 'Người dùng';
        
        // Validate reviewId
        if (!reviewId) return;
        
        // Cập nhật form trả lời
        replyReviewParentId.value = reviewId;
        replyReviewLabel.textContent = 'Đang trả lời đánh giá của: ' + username;
        
        // Di chuyển form đến vị trí phù hợp
        var commentItem = btn.closest('.comment-item');
        if (commentItem && replyReviewBox.parentNode !== commentItem) {
            commentItem.after(replyReviewBox);
        }
        
        // Hiển thị form và focus vào input
        replyReviewBox.style.display = 'block';
        replyReviewInput.focus();
    });
})();

/**
 * PHẦN 8: USER MENU DROPDOWN
 * Xử lý mở/đóng menu dropdown của user
 */
(function() {
    var menu = document.querySelector('.user-menu');
    if (!menu) return;
    var icon = menu.querySelector('.user-icon');
    if (!icon) return;

    icon.addEventListener('click', function (e) {
        e.stopPropagation();
        menu.classList.toggle('open');
    });

    document.addEventListener('click', function () {
        menu.classList.remove('open');
    });
})();

