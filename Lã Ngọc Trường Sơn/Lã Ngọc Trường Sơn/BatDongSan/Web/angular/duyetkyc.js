var app = angular.module('AppBatDongSan', ['Chung']);

/* Admin duyệt hồ sơ KYC. Ảnh giấy tờ cần token nên tải qua $http rồi mới hiển thị. */
app.controller('DuyetKycCtrl', function ($scope, $http, Auth, Tep) {
    if (!Auth.batBuocDangNhap(['QUAN_TRI'])) return;
    var api = current_url + '/api/Kyc';
    $scope.loc = { trangThai: 'Chờ duyệt', trang: 1, soDong: 10 };

    $scope.Tai = function () {
        $http.post(api + '/danh-sach', $scope.loc).then(function (response) {
            $scope.ketQua = response.data;
        });
    };

    $scope.Tim = function () {
        $scope.loc.trang = 1;
        $scope.Tai();
    };

    $scope.Xem = function (maHoSoKyc) {
        $http.get(api + '/chi-tiet/' + maHoSoKyc).then(function (response) {
            var hoSo = response.data;
            $scope.hoSo = hoSo;
            $scope.anh = [
                { ten: 'Mặt trước', loai: 'mat-truoc', co: hoSo.anhMatTruoc },
                { ten: 'Mặt sau', loai: 'mat-sau', co: hoSo.anhMatSau },
                { ten: 'Chân dung', loai: 'chan-dung', co: hoSo.anhChanDung }
            ].filter(function (a) { return a.co; });
            $scope.anh.forEach(function (a) {
                Tep.layAnh('/api/Kyc/' + maHoSoKyc + '/anh/' + a.loai).then(
                    function (url) { a.url = url; },
                    function () { a.loi = true; });
            });
        });
    };

    $scope.Dong = function () {
        ($scope.anh || []).forEach(function (a) { if (a.url) URL.revokeObjectURL(a.url); });
        $scope.hoSo = null;
    };

    function XongViec() {
        $scope.Dong();
        $scope.Tai();
    }

    $scope.Duyet = function () {
        if (!confirm('Xác nhận hồ sơ của ' + $scope.hoSo.hoTen + ' hợp lệ?')) return;
        $http.post(api + '/' + $scope.hoSo.maHoSoKyc + '/duyet', {}).then(XongViec);
    };

    $scope.TuChoi = function () {
        var lyDo = prompt('Lý do từ chối:');
        if (!lyDo) return;
        $http.post(api + '/' + $scope.hoSo.maHoSoKyc + '/tu-choi', { lyDo: lyDo }).then(XongViec);
    };

    $scope.Tai();
});
