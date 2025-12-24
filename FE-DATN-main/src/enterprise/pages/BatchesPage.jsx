// src/enterprise/pages/BatchesPage.jsx
import { useState, useEffect } from "react";

function BatchesPage() {
  const [batches, setBatches] = useState([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState(null);
  const [formData, setFormData] = useState({
    sanPhamId: "",
    maLo: "",
    ngaySanXuat: "",
    hanSuDung: "",
    soLuong: "",
    tieuChuanApDung: "",
    ketQuaKiemNghiem: "",
    trangThai: "ACTIVE",
  });

  const API_BASE = "http://localhost:5081/api";
  const enterpriseId = localStorage.getItem("currentEnterpriseId");

  // Fetch danh sách lô hàng
  useEffect(() => {
    fetchBatches();
  }, []);

  const fetchBatches = async () => {
    try {
      setLoading(true);
      setError("");
      
      // TODO: Thay đổi endpoint để lấy lô hàng theo doanh nghiệp
      const res = await fetch(`${API_BASE}/LoHangs`, {
        headers: {
          Authorization: `Bearer ${localStorage.getItem("accessToken")}`,
        },
      });

      if (!res.ok) throw new Error("Không thể tải danh sách lô hàng");

      const result = await res.json();
      console.log("API Response:", result); // Debug
      
      // Handle cả 2 format: { data: [...] } hoặc trực tiếp [...]
      const data = result.data || result || [];
      setBatches(Array.isArray(data) ? data : []);
    } catch (err) {
      console.error("Fetch error:", err); // Debug
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: value,
    }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();

    if (!formData.sanPhamId || !formData.maLo || !formData.ngaySanXuat) {
      setError("Vui lòng điền đầy đủ thông tin bắt buộc");
      return;
    }

    try {
      setLoading(true);
      setError("");

      const payload = {
        sanPhamId: formData.sanPhamId,
        maLo: formData.maLo,
        ngaySanXuat: formData.ngaySanXuat,
        hanSuDung: formData.hanSuDung || null,
        soLuong: formData.soLuong ? parseInt(formData.soLuong) : null,
        tieuChuanApDung: formData.tieuChuanApDung || null,
        ketQuaKiemNghiem: formData.ketQuaKiemNghiem || null,
        trangThai: formData.trangThai,
      };

      const url = editingId
        ? `${API_BASE}/LoHangs/${editingId}`
        : `${API_BASE}/LoHangs`;

      const method = editingId ? "PUT" : "POST";

      const res = await fetch(url, {
        method,
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${localStorage.getItem("accessToken")}`,
        },
        body: JSON.stringify(payload),
      });

      const result = await res.json();

      if (!res.ok) {
        throw new Error(result.error || result.message || "Lỗi khi lưu lô hàng");
      }

      // Refresh danh sách
      await fetchBatches();

      // Reset form
      setShowForm(false);
      setEditingId(null);
      setFormData({
        sanPhamId: "",
        maLo: "",
        ngaySanXuat: "",
        hanSuDung: "",
        soLuong: "",
        tieuChuanApDung: "",
        ketQuaKiemNghiem: "",
        trangThai: "ACTIVE",
      });
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleEdit = (batch) => {
    setEditingId(batch.id);
    setFormData({
      sanPhamId: batch.sanPhamId,
      maLo: batch.maLo,
      ngaySanXuat: batch.ngaySanXuat,
      hanSuDung: batch.hanSuDung || "",
      soLuong: batch.soLuong || "",
      tieuChuanApDung: batch.tieuChuanApDung || "",
      ketQuaKiemNghiem: batch.ketQuaKiemNghiem || "",
      trangThai: batch.trangThai,
    });
    setShowForm(true);
  };

  const handleDelete = async (id) => {
    if (!confirm("Bạn chắc chắn muốn xóa lô hàng này?")) return;

    try {
      setLoading(true);
      const res = await fetch(`${API_BASE}/LoHangs/${id}`, {
        method: "DELETE",
        headers: {
          Authorization: `Bearer ${localStorage.getItem("accessToken")}`,
        },
      });

      if (!res.ok) throw new Error("Không thể xóa lô hàng");

      await fetchBatches();
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  const handleCancel = () => {
    setShowForm(false);
    setEditingId(null);
    setFormData({
      sanPhamId: "",
      maLo: "",
      ngaySanXuat: "",
      hanSuDung: "",
      soLuong: "",
      tieuChuanApDung: "",
      ketQuaKiemNghiem: "",
      trangThai: "ACTIVE",
    });
  };

  return (
    <>
      <div className="page-header">
        <div>
          <h1 className="page-title">Lô hàng &amp; QR</h1>
          <p className="page-subtitle">
            Tạo, quản lý lô hàng và sinh mã QR cho từng lô.
          </p>
        </div>
        <button className="btn-primary" onClick={() => setShowForm(true)}>
          + Thêm lô hàng
        </button>
      </div>

      {error && <div className="alert-error">{error}</div>}

      {/* FORM THÊMMỚI / CHỈNH SỬA */}
      {showForm && (
        <div className="form-container">
          <form onSubmit={handleSubmit} className="batch-form">
            <h3>{editingId ? "Chỉnh sửa lô hàng" : "Thêm lô hàng mới"}</h3>

            <div className="form-group">
              <label>Sản phẩm ID *</label>
              <input
                type="text"
                name="sanPhamId"
                value={formData.sanPhamId}
                onChange={handleInputChange}
                placeholder="ID sản phẩm"
                required
              />
            </div>

            <div className="form-group">
              <label>Mã lô *</label>
              <input
                type="text"
                name="maLo"
                value={formData.maLo}
                onChange={handleInputChange}
                placeholder="Mã lô hàng"
                required
              />
            </div>

            <div className="form-row">
              <div className="form-group">
                <label>Ngày sản xuất *</label>
                <input
                  type="date"
                  name="ngaySanXuat"
                  value={formData.ngaySanXuat}
                  onChange={handleInputChange}
                  required
                />
              </div>

              <div className="form-group">
                <label>Hạn sử dụng</label>
                <input
                  type="date"
                  name="hanSuDung"
                  value={formData.hanSuDung}
                  onChange={handleInputChange}
                />
              </div>
            </div>

            <div className="form-group">
              <label>Số lượng</label>
              <input
                type="number"
                name="soLuong"
                value={formData.soLuong}
                onChange={handleInputChange}
                placeholder="Số lượng"
              />
            </div>

            <div className="form-group">
              <label>Tiêu chuẩn áp dụng</label>
              <textarea
                name="tieuChuanApDung"
                value={formData.tieuChuanApDung}
                onChange={handleInputChange}
                placeholder="Tiêu chuẩn áp dụng"
                rows="3"
              />
            </div>

            <div className="form-group">
              <label>Kết quả kiểm nghiệm</label>
              <textarea
                name="ketQuaKiemNghiem"
                value={formData.ketQuaKiemNghiem}
                onChange={handleInputChange}
                placeholder="Kết quả kiểm nghiệm"
                rows="3"
              />
            </div>

            <div className="form-group">
              <label>Trạng thái</label>
              <select
                name="trangThai"
                value={formData.trangThai}
                onChange={handleInputChange}
              >
                <option value="ACTIVE">Đang hoạt động</option>
                <option value="REVOKED">Đã bị thu hồi</option>
                <option value="PENDING">Chờ kích hoạt</option>
              </select>
            </div>

            <div className="form-actions">
              <button type="submit" className="btn-primary" disabled={loading}>
                {loading ? "Đang lưu..." : editingId ? "Cập nhật" : "Thêm mới"}
              </button>
              <button
                type="button"
                className="btn-secondary"
                onClick={handleCancel}
              >
                Hủy
              </button>
            </div>
          </form>
        </div>
      )}

      {/* DANH SÁCH LÔ HÀNG */}
      <div className="table-container">
        {loading && !showForm ? <p>Đang tải...</p> : null}

        {!loading && batches.length === 0 && !showForm ? (
          <p>Không có lô hàng nào. Hãy thêm lô hàng mới.</p>
        ) : null}

        {batches.length > 0 && (
          <table className="data-table">
            <thead>
              <tr>
                <th>Mã lô</th>
                <th>Sản phẩm ID</th>
                <th>Ngày sản xuất</th>
                <th>Hạn sử dụng</th>
                <th>Số lượng</th>
                <th>Trạng thái</th>
                <th>Thao tác</th>
              </tr>
            </thead>
            <tbody>
              {batches.map((batch) => (
                <tr key={batch.id}>
                  <td>{batch.maLo}</td>
                  <td>{batch.sanPhamId}</td>
                  <td>{batch.ngaySanXuat}</td>
                  <td>{batch.hanSuDung || "-"}</td>
                  <td>{batch.soLuong || "-"}</td>
                  <td>
                    <span
                      className={`tag-status ${
                        batch.trangThai === "ACTIVE" ? "active" : "pending"
                      }`}
                    >
                      {batch.trangThai}
                    </span>
                  </td>
                  <td>
                    <button
                      className="btn-edit"
                      onClick={() => handleEdit(batch)}
                      disabled={loading}
                    >
                      Sửa
                    </button>
                    <button
                      className="btn-delete"
                      onClick={() => handleDelete(batch.id)}
                      disabled={loading}
                    >
                      Xóa
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>

      <style>{`
        .page-header {
          display: flex;
          justify-content: space-between;
          align-items: center;
          margin-bottom: 30px;
        }

        .form-container {
          background: white;
          border: 1px solid #e5e7eb;
          border-radius: 8px;
          padding: 20px;
          margin-bottom: 30px;
          box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
        }

        .batch-form h3 {
          margin: 0 0 20px 0;
          font-size: 18px;
          font-weight: 600;
        }

        .form-row {
          display: grid;
          grid-template-columns: 1fr 1fr;
          gap: 15px;
        }

        .form-actions {
          display: flex;
          gap: 10px;
          margin-top: 20px;
        }

        .btn-edit,
        .btn-delete {
          padding: 6px 12px;
          font-size: 13px;
          border: none;
          border-radius: 4px;
          cursor: pointer;
          margin-right: 5px;
        }

        .btn-edit {
          background-color: #3b82f6;
          color: white;
        }

        .btn-edit:hover {
          background-color: #2563eb;
        }

        .btn-delete {
          background-color: #ef4444;
          color: white;
        }

        .btn-delete:hover {
          background-color: #dc2626;
        }

        .btn-edit:disabled,
        .btn-delete:disabled {
          opacity: 0.5;
          cursor: not-allowed;
        }

        .table-container {
          background: white;
          border: 1px solid #e5e7eb;
          border-radius: 8px;
          overflow: hidden;
          box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
        }

        .alert-error {
          background-color: #fee2e2;
          border: 1px solid #fecaca;
          color: #991b1b;
          padding: 12px 16px;
          border-radius: 6px;
          margin-bottom: 20px;
        }
      `}</style>
    </>
  );
}

export default BatchesPage;