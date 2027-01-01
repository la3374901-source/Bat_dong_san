namespace Model;

/// <summary>Kết quả danh sách có phân trang phía máy chủ.</summary>
public class PhanTrangModel<T>
{
    public int TongSoBanGhi { get; set; }
    public int Trang { get; set; }
    public int SoDong { get; set; }
    public List<T> DuLieu { get; set; } = new();
}
