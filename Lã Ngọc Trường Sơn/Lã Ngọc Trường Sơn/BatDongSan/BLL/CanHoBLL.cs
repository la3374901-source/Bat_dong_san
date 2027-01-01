using System.Globalization;
using System.Text.Json;
using System.Text.RegularExpressions;
using BLL.Helper;
using DAL;
using Model;

namespace BLL;

public class CanHoBLL : ICanHoBLL
{
    private static readonly string[] CotBatBuoc = { "KyHieuDuAn", "MaSoCan", "Tang", "DienTich", "GiaBan", "GiaChoThue" };
    private static readonly string[] CotTuyChon = { "SoPhongNgu", "SoPhongTam" };

    private readonly ICanHoDAL _dal;

    public CanHoBLL(ICanHoDAL dal) => _dal = dal;

    public CanHoChiTietModel Them(int maTaiKhoan, CanHoThemModel model)
    {
        KiemTraGia(model);
        model.MaSoCan = model.MaSoCan.Trim().ToUpperInvariant();
        return LayChiTiet(_dal.Them(maTaiKhoan, model));
    }

    public CanHoChiTietModel CapNhat(int maTaiKhoan, int maCanHo, CanHoCapNhatModel model)
    {
        KiemTraGia(model);
        _dal.CapNhat(maTaiKhoan, maCanHo, model);
        return LayChiTiet(maCanHo);
    }

    private static void KiemTraGia(CanHoCapNhatModel model)
    {
        if (model.GiaBan is null && model.GiaChoThue is null)
        {
            throw new ArgumentException("Phải nhập giá bán hoặc giá cho thuê.");
        }
    }

    public void XoaMem(int maTaiKhoan, int maCanHo) => _dal.XoaMem(maTaiKhoan, maCanHo);

    public CanHoChiTietModel LayChiTiet(int maCanHo) =>
        _dal.LayChiTiet(maCanHo) ?? throw new KeyNotFoundException($"Không tìm thấy căn hộ có mã {maCanHo}.");

    public PhanTrangModel<CanHoModel> TimKiem(CanHoTimKiemModel model)
    {
        var data = _dal.TimKiem(model, out var tongSo);
        return new PhanTrangModel<CanHoModel> { TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data };
    }

    public KetQuaNhapModel NhapCsv(int maTaiKhoan, Stream tep)
    {
        var (phanCach, dong) = TepCsv.Doc(tep, CotBatBuoc, CotTuyChon);

        var loi = dong
            .Where(d => d.GiaTri["MaSoCan"].Length > 0 && !Regex.IsMatch(d.GiaTri["MaSoCan"], @"^[A-Za-z0-9_\-\.]+$"))
            .Select(d => new LoiNhapModel { Dong = d.Dong, Ma = d.GiaTri["MaSoCan"], Loi = "Mã căn phải không dấu, không khoảng trắng" })
            .ToList();
        if (loi.Count > 0) return new KetQuaNhapModel { DanhSachLoi = loi };

        var json = JsonSerializer.Serialize(dong.Select(d =>
        {
            // Tệp phân cách bằng ';' thường viết số thập phân bằng dấu phẩy (65,5).
            if (phanCach == ';') d.GiaTri["DienTich"] = d.GiaTri["DienTich"].Replace(',', '.');
            var o = d.GiaTri.ToDictionary(x => x.Key, x => (object)x.Value);
            o["Dong"] = d.Dong;
            return o;
        }));
        return _dal.Nhap(maTaiKhoan, json);
    }

    public byte[] XuatCsv(CanHoTimKiemModel model)
    {
        var dong = new List<CanHoModel>();
        model.SoDong = 10_000;
        model.Trang = 1;
        int tongSo;
        do
        {
            dong.AddRange(_dal.TimKiem(model, out tongSo));
            model.Trang++;
        } while (dong.Count < tongSo);

        var inv = CultureInfo.InvariantCulture;
        return TepCsv.Ghi(
            new[] { "KyHieuDuAn", "MaSoCan", "Tang", "DienTich", "SoPhongNgu", "SoPhongTam", "GiaBan", "GiaChoThue", "TrangThai" },
            dong.Select(c => new[]
            {
                c.KyHieuDuAn, c.MaSoCan, c.Tang.ToString(inv), c.DienTich.ToString(inv), c.SoPhongNgu.ToString(inv),
                c.SoPhongTam.ToString(inv), c.GiaBan?.ToString(inv), c.GiaChoThue?.ToString(inv), c.TrangThai
            }));
    }
}
