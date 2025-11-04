import tkinter as tk
from tkinter import ttk, filedialog, messagebox
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg
import os


root = tk.Tk()
root.title("CSV Data Visualizer")
root.geometry("1200x1100")
root.config(bg="#56ffeb")

df = None 


fig, ax = plt.subplots(figsize=(10, 5))  
canvas = FigureCanvasTkAgg(fig, master=root)
canvas.get_tk_widget().pack(fill=tk.BOTH, expand=True, pady=40)


def load_csv(auto=False):
    """Load CSV file (manual or automatic at startup)"""
    global df

    if auto:
        file_path = os.path.join(os.path.dirname(__file__), "employee_data.csv")
    else:
        file_path = filedialog.askopenfilename(title="Select CSV File", filetypes=[("CSV Files", "*.csv")])

    if not os.path.exists(file_path):
        messagebox.showerror("Error", f"CSV file not found!\n{file_path}")
        return

    try:
        
        try:
            df = pd.read_csv(file_path)
        except UnicodeDecodeError:
            df = pd.read_csv(file_path, encoding="latin1")

        messagebox.showinfo("Success", f"Loaded file: {os.path.basename(file_path)}")
        update_columns()
        show_summary()
    except Exception as e:
        messagebox.showerror("Error", f"Failed to load CSV.\n{e}")

def update_columns():
    """Update dropdowns with column names"""
    if df is not None:
        columns = list(df.columns)
        x_menu["values"] = columns
        y_menu["values"] = columns
        if len(columns) > 1:
            x_menu.current(0)
            y_menu.current(1)

def plot_graph():
    """Plot selected data"""
    if df is None:
        messagebox.showwarning("Warning", "Please load a CSV file first.")
        return

    x_col = x_menu.get()
    y_col = y_menu.get()
    chart_type = chart_option.get()

    try:
        x_data = np.array(df[x_col])
        y_data = np.array(df[y_col])
    except Exception as e:
        messagebox.showerror("Error", f"Cannot plot data.\n{e}")
        return

    ax.clear()

    if chart_type == "Line Chart":
        ax.plot(x_data, y_data, color="blue", marker="o")
    elif chart_type == "Bar Chart":
        ax.bar(x_data, y_data, color="orange")
    elif chart_type == "Scatter Plot":
        ax.scatter(x_data, y_data, color="green")

    ax.set_title(f"{chart_type} of {y_col} vs {x_col}")
    ax.set_xlabel(x_col)
    ax.set_ylabel(y_col)
    ax.grid(True)
    fig.tight_layout()
    canvas.draw()

def show_summary():
    """Show average salary by department"""
    if df is None or "Department" not in df.columns or "Salary" not in df.columns:
        summary_label.config(text="Average Salary by Department: N/A")
        return

    summary = df.groupby("Department")["Salary"].mean()
    text = "Average Salary by Department:\n"
    for dept, val in summary.items():
        text += f"• {dept}: ₹{np.round(val, 2)}\n"
    summary_label.config(text=text)

def save_chart():
    """Save chart"""
    if df is None:
        messagebox.showwarning("Warning", "Please plot a chart first.")
        return
    file_path = filedialog.asksaveasfilename(defaultextension=".png", filetypes=[("PNG files", "*.png")])
    if file_path:
        fig.savefig(file_path)
        messagebox.showinfo("Saved", f"Chart saved as {file_path}")


control_frame = tk.Frame(root, bg="#e8e8e8", padx=10, pady=10)
control_frame.pack(fill=tk.X, pady=5)

tk.Button(control_frame, text="📂 Load CSV", command=load_csv, bg="#0078D7", fg="white", padx=10, pady=5).grid(row=0, column=0, padx=10)

tk.Label(control_frame, text="X-axis:", bg="#e8e8e8").grid(row=0, column=1)
x_menu = ttk.Combobox(control_frame, width=30)
x_menu.grid(row=0, column=2, padx=10)

tk.Label(control_frame, text="Y-axis:", bg="#e8e8e8").grid(row=0, column=3)
y_menu = ttk.Combobox(control_frame, width=15)
y_menu.grid(row=0, column=4, padx=10)

tk.Label(control_frame, text="Chart Type:", bg="#e8e8e8").grid(row=0, column=5)
chart_option = ttk.Combobox(control_frame, values=["Line Chart", "Bar Chart", "Scatter Plot"], width=15)
chart_option.current(0)
chart_option.grid(row=0, column=6, padx=10)

tk.Button(control_frame, text="📊 Plot Graph", command=plot_graph, bg="#28a745", fg="white", padx=10, pady=5).grid(row=0, column=7, padx=10)
tk.Button(control_frame, text="💾 Save Chart", command=save_chart, bg="#6c63ff", fg="white", padx=10, pady=5).grid(row=0, column=8, padx=10)

summary_label = tk.Label(root, text="Average Salary by Department: N/A", bg="#f5f5f5", font=("Arial", 11))
summary_label.pack(pady=10)

load_csv(auto=True)

root.mainloop()  