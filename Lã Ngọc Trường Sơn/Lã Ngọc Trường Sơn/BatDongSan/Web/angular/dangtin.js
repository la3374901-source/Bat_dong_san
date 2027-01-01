var app = angular.module('AppBatDongSan', ['Chung']);

/* dangtin.html?maCanHo=5 : tạo tin cho căn hộ ; dangtin.html?id=10 : sửa tin và quản lý ảnh */
app.controller('DangTinCtrl', function ($scope, $http, Auth, Tep) {
    if (!Auth.batBuocDangNhap()) return;
    if (!Auth.laMoiGioi()) {
        window.location.href = 'index.html';
        return;
    }
    var api = current_url + '/api/TinDang';
    var thamSo = new URLSearchParams(window.location.search);
    var maCanHo = Number(thamSo.get('maCanHo'));

    $scope.host = current_url;
    $scope.maTinDang = Number(thamSo.get('id')) || null;
    $scope.model = { maCanHo: maCanHo, tieuDe: '', loaiGiaoDich: 'Bán', moTa: '', guiDuyet: false };

    // Điền sẵn giá niêm yết của căn hộ theo loại giao dịch
    $scope.GoiYGia = function () {
        if (!$scope.maTinDang && $scope.canHo) {
            $scope.model.giaNiemYet = $scope.model.loaiGiaoDich === 'Bán' ? $scope.canHo.giaBan : $scope.canHo.giaChoThue;
        }
    };

    $scope.LoadCanHo = function (id) {
        $http.get(current_url + '/api/CanHo/chi-tiet/' + id).then(function (response) {
            $scope.canHo = response.data;
            if (!$scope.maTinDang && !$scope.canHo.giaBan) $scope.model.loaiGiaoDich = 'Cho thuê';
            $scope.GoiYGia();
        });
    };

    $scope.LoadTin = function () {
        $http.get(api + '/chi-tiet/' + $scope.maTinDang).then(function (response) {
            var tin = response.data;
            $scope.model = { tieuDe: tin.tieuDe, loaiGiaoDich: tin.loaiGiaoDich, giaNiemYet: tin.giaNiemYet, moTa: tin.moTa };
            $scope.hinhAnh = tin.hinhAnh;
            $scope.LoadCanHo(tin.maCanHo);
        });
    };

    $scope.Luu = function () {
        if ($scope.maTinDang) {
            $http.put(api + '/cap-nhat/' + $scope.maTinDang, $scope.model).then(function (response) {
                alert('Đã lưu. Trạng thái tin: ' + response.data.trangThai + '.');
            });
        } else {
            $http.post(api + '/them', $scope.model).then(function (response) {
                // Chuyển sang chế độ sửa để thêm ảnh
                window.location.href = 'dangtin.html?id=' + response.data.maTinDang;
            });
        }
    };

    $scope.ThemAnh = function (tep) {
        Tep.gui('/api/TinDang/' + $scope.maTinDang + '/them-anh', tep).then($scope.LoadTin);
    };

    $scope.XoaAnh = function (anh) {
        if (!confirm('Gỡ ảnh này?')) return;
        $http.delete(api + '/' + $scope.maTinDang + '/xoa-anh/' + anh.maAnh).then($scope.LoadTin);
    };

    if ($scope.maTinDang) $scope.LoadTin();
    else if (maCanHo) $scope.LoadCanHo(maCanHo);
    else window.location.href = 'index.html';
});
