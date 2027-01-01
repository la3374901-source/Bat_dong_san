namespace Model;

/// <summary>Kết quả môi giới tra khách theo email trước khi lập hợp đồng.</summary>
public class KhachHangTraCuuModel
{
    public int MaKhachHang { get; set; }
    public string HoTen { get; set; } = "";
    public string TrangThaiKyc { get; set; } = "";
}
