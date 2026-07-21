// Quản lý trạng thái so sánh sản phẩm (NovaTech Compare System)
(function() {
    var maxCompare = 3;
    var compareKey = 'novatech_compare_list';

    // Lấy danh sách so sánh từ localStorage
    function getCompareList() {
        try {
            var list = localStorage.getItem(compareKey);
            return list ? JSON.parse(list) : [];
        } catch (e) {
            return [];
        }
    }

    // Lưu danh sách so sánh vào localStorage
    function saveCompareList(list) {
        try {
            localStorage.setItem(compareKey, JSON.stringify(list));
        } catch (e) {}
    }

    // Cập nhật trạng thái các checkbox so sánh trên trang
    function updateCheckboxes() {
        var list = getCompareList();
        var checkboxes = document.querySelectorAll('.compare-checkbox');
        checkboxes.forEach(function(cb) {
            var id = cb.getAttribute('data-id');
            var isChecked = list.some(function(item) {
                return item.id == id;
            });
            cb.checked = isChecked;
        });
    }

    // Vẽ thanh so sánh nổi
    function renderFloatingBar() {
        var list = getCompareList();
        var bar = document.getElementById('compareFloatingBar');
        var container = document.getElementById('compareItemsContainer');
        if (!bar || !container) return;

        if (list.length === 0) {
            bar.classList.remove('show');
            return;
        }

        container.innerHTML = '';
        list.forEach(function(item) {
            var itemEl = document.createElement('div');
            itemEl.className = 'compare-product-item';
            
            var imgSrc = item.img ? (window.contextPath + '/images/' + item.img) : 'https://via.placeholder.com/50';
            itemEl.innerHTML = `
                <img class="compare-product-img" src="${imgSrc}" alt="${item.name}">
                <span class="compare-product-name">${item.name}</span>
                <button class="compare-remove-btn" data-id="${item.id}">&times;</button>
            `;
            
            // Xử lý nút xóa nhanh sản phẩm khỏi thanh
            itemEl.querySelector('.compare-remove-btn').addEventListener('click', function(e) {
                e.stopPropagation();
                removeFromCompare(item.id);
            });
            
            container.appendChild(itemEl);
        });

        bar.classList.add('show');
    }

    // Thêm sản phẩm vào so sánh
    function addToCompare(product) {
        var list = getCompareList();
        if (list.some(function(item) { return item.id == product.id; })) {
            return; // Đã tồn tại
        }
        if (list.length >= maxCompare) {
            alert('Bạn chỉ có thể so sánh tối đa ' + maxCompare + ' sản phẩm cùng lúc.');
            updateCheckboxes();
            return;
        }
        list.push(product);
        saveCompareList(list);
        updateCheckboxes();
        renderFloatingBar();
    }

    // Xóa sản phẩm khỏi so sánh
    function removeFromCompare(id) {
        var list = getCompareList();
        list = list.filter(function(item) {
            return item.id != id;
        });
        saveCompareList(list);
        updateCheckboxes();
        renderFloatingBar();
    }

    // Khởi tạo các sự kiện
    function init() {
        // Lưu contextPath từ context của website
        window.contextPath = window.contextPath || '';
        
        // Listen changes on compare checkboxes
        document.addEventListener('change', function(e) {
            if (e.target && e.target.classList.contains('compare-checkbox')) {
                var cb = e.target;
                var id = cb.getAttribute('data-id');
                var name = cb.getAttribute('data-name');
                var img = cb.getAttribute('data-img');

                if (cb.checked) {
                    addToCompare({ id: id, name: name, img: img });
                } else {
                    removeFromCompare(id);
                }
            }
        });

        // Cập nhật giao diện ban đầu
        updateCheckboxes();
        renderFloatingBar();
    }

    // Expose functions globally
    window.goToComparePage = function() {
        var list = getCompareList();
        if (list.length === 0) return;
        var ids = list.map(function(item) { return item.id; }).join(',');
        window.location.href = window.contextPath + '/compare?ids=' + ids;
    };

    // Đợi DOM load xong để chạy
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
})();
