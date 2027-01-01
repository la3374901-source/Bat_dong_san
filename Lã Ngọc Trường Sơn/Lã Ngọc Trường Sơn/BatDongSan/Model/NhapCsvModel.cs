namespace Model;

public class LoiNhapModel
{
    public int Dong { get; set; }
    public string? Ma { get; set; }
    public string Loi { get; set; } = "";
}

/// <summary>Có bất kỳ dòng lỗi nào thì không nhập dòng nào.</summary>
public class KetQuaNhapModel
{
    public int SoDaNhap { get; set; }
    public List<LoiNhapModel> DanhSachLoi { get; set; } = new();
}
