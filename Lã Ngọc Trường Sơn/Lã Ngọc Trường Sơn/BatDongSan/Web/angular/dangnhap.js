var app = angular.module('AppBatDongSan', ['Chung']);

app.controller('DangNhapCtrl', function ($scope, $http, Auth) {
    $scope.model = { email: '', matKhau: '' };

    $scope.Mau = function (email) {
        $scope.model = { email: email, matKhau: 'Abc@123456' };
    };

    $scope.DangNhap = function () {
        $http.post(current_url + '/api/TaiKhoan/dang-nhap', $scope.model).then(function (response) {
            localStorage.setItem('user', JSON.stringify(response.data));
            window.location.href = Auth.trangChu();
        });
    };
});
