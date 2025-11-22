<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Student Management System</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
            min-height: 100vh;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 10px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
            padding: 30px;
        }
        
        h1 {
            color: #333;
            text-align: center;
            margin-bottom: 30px;
            font-size: 2.5em;
        }
        
        .form-section {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 30px;
        }
        
        .form-section h2 {
            color: #667eea;
            margin-bottom: 15px;
            font-size: 1.5em;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 15px;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
        }
        
        label {
            font-weight: 600;
            margin-bottom: 5px;
            color: #555;
        }
        
        input {
            padding: 10px;
            border: 2px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        
        input:focus {
            outline: none;
            border-color: #667eea;
        }
        
        .btn-group {
            display: flex;
            gap: 10px;
            margin-top: 15px;
        }
        
        button {
            padding: 12px 25px;
            border: none;
            border-radius: 5px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .btn-primary {
            background: #667eea;
            color: white;
        }
        
        .btn-primary:hover {
            background: #5568d3;
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.4);
        }
        
        .btn-secondary {
            background: #6c757d;
            color: white;
        }
        
        .btn-secondary:hover {
            background: #5a6268;
        }
        
        .btn-success {
            background: #28a745;
            color: white;
        }
        
        .btn-warning {
            background: #ffc107;
            color: #333;
        }
        
        .btn-danger {
            background: #dc3545;
            color: white;
        }
        
        .btn-sm {
            padding: 6px 12px;
            font-size: 12px;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        
        thead {
            background: #667eea;
            color: white;
        }
        
        th, td {
            padding: 15px;
            text-align: left;
        }
        
        th {
            font-weight: 600;
            text-transform: uppercase;
            font-size: 12px;
            letter-spacing: 1px;
        }
        
        tbody tr {
            border-bottom: 1px solid #eee;
            transition: background 0.2s;
        }
        
        tbody tr:hover {
            background: #f8f9fa;
        }
        
        .actions {
            display: flex;
            gap: 5px;
        }
        
        .message {
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            display: none;
        }
        
        .message.success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        
        .message.error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        
        .message.show {
            display: block;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎓 Student Management System</h1>
        
        <!-- Message Area -->
        <div id="message" class="message"></div>
        
        <!-- Add/Update Form -->
        <div class="form-section">
            <h2 id="formTitle">Add New Student</h2>
            <form id="studentForm">
                <input type="hidden" id="studentId">
                <div class="form-grid">
                    <div class="form-group">
                        <label for="firstName">First Name *</label>
                        <input type="text" id="firstName" required>
                    </div>
                    <div class="form-group">
                        <label for="lastName">Last Name *</label>
                        <input type="text" id="lastName" required>
                    </div>
                    <div class="form-group">
                        <label for="email">Email *</label>
                        <input type="email" id="email" required>
                    </div>
                    <div class="form-group">
                        <label for="age">Age</label>
                        <input type="number" id="age" min="1" max="150">
                    </div>
                </div>
                <div class="btn-group">
                    <button type="submit" class="btn-primary" id="submitBtn">Add Student</button>
                    <button type="button" class="btn-secondary" id="cancelBtn" onclick="resetForm()" style="display:none;">Cancel</button>
                </div>
            </form>
        </div>
        
        <!-- Students Table -->
        <div>
            <h2>All Students</h2>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>First Name</th>
                        <th>Last Name</th>
                        <th>Email</th>
                        <th>Age</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="studentsTable">
                    <!-- Students will be loaded here -->
                </tbody>
            </table>
        </div>
    </div>

    <script>
        // Load students on page load
        document.addEventListener('DOMContentLoaded', function() {
            loadStudents();
        });

        // Load all students (GET)
        function loadStudents() {
            fetch('/api/students')
                .then(response => response.json())
                .then(students => {
                    console.log('Students loaded:', students);
                    const tbody = document.getElementById('studentsTable');
                    tbody.innerHTML = '';
                    
                    if (students.length === 0) {
                        tbody.innerHTML = '<tr><td colspan="6" style="text-align:center;">No students found</td></tr>';
                        return;
                    }
                    
                    students.forEach(student => {
                        const row = document.createElement('tr');
                        row.innerHTML = 
                            '<td>' + (student.id || '') + '</td>' +
                            '<td>' + (student.firstName || '') + '</td>' +
                            '<td>' + (student.lastName || '') + '</td>' +
                            '<td>' + (student.email || '') + '</td>' +
                            '<td>' + (student.age || 'N/A') + '</td>' +
                            '<td class="actions">' +
                                '<button class="btn-warning btn-sm" onclick="editStudent(' + student.id + ')">Edit</button>' +
                                '<button class="btn-danger btn-sm" onclick="deleteStudent(' + student.id + ')">Delete</button>' +
                            '</td>';
                        tbody.appendChild(row);
                    });
                })
                .catch(error => {
                    console.error('Error loading students:', error);
                    showMessage('Error loading students!', 'error');
                });
        }

        // Add or Update student (POST/PUT)
        document.getElementById('studentForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const id = document.getElementById('studentId').value;
            const ageValue = document.getElementById('age').value;
            const student = {
                firstName: document.getElementById('firstName').value,
                lastName: document.getElementById('lastName').value,
                email: document.getElementById('email').value,
                age: ageValue ? parseInt(ageValue) : null
            };
            
            const url = id ? '/api/students/' + id : '/api/students';
            const method = id ? 'PUT' : 'POST';
            
            fetch(url, {
                method: method,
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(student)
            })
            .then(response => {
                if (response.ok) {
                    return response.json();
                }
                throw new Error('Failed to save student');
            })
            .then(data => {
                showMessage(id ? 'Student updated successfully!' : 'Student added successfully!', 'success');
                resetForm();
                loadStudents();
            })
            .catch(error => {
                console.error('Error:', error);
                showMessage('Error saving student!', 'error');
            });
        });

        // Edit student (GET by ID)
        function editStudent(id) {
            fetch('/api/students/' + id)
                .then(response => response.json())
                .then(student => {
                    document.getElementById('studentId').value = student.id;
                    document.getElementById('firstName').value = student.firstName;
                    document.getElementById('lastName').value = student.lastName;
                    document.getElementById('email').value = student.email;
                    document.getElementById('age').value = student.age || '';
                    
                    document.getElementById('formTitle').textContent = 'Update Student';
                    document.getElementById('submitBtn').textContent = 'Update Student';
                    document.getElementById('cancelBtn').style.display = 'inline-block';
                    
                    // Scroll to form
                    window.scrollTo({ top: 0, behavior: 'smooth' });
                })
                .catch(error => {
                    console.error('Error:', error);
                    showMessage('Error loading student details!', 'error');
                });
        }

        // Delete student (DELETE)
        function deleteStudent(id) {
            if (!confirm('Are you sure you want to delete this student?')) {
                return;
            }
            
            fetch('/api/students/' + id, {
                method: 'DELETE'
            })
            .then(response => {
                if (response.ok || response.status === 204) {
                    showMessage('Student deleted successfully!', 'success');
                    loadStudents();
                } else {
                    throw new Error('Failed to delete student');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                showMessage('Error deleting student!', 'error');
            });
        }

        // Reset form
        function resetForm() {
            document.getElementById('studentForm').reset();
            document.getElementById('studentId').value = '';
            document.getElementById('formTitle').textContent = 'Add New Student';
            document.getElementById('submitBtn').textContent = 'Add Student';
            document.getElementById('cancelBtn').style.display = 'none';
        }

        // Show message
        function showMessage(text, type) {
            const messageDiv = document.getElementById('message');
            messageDiv.textContent = text;
            messageDiv.className = 'message ' + type + ' show';
            
            setTimeout(function() {
                messageDiv.classList.remove('show');
            }, 3000);
        }
    </script>
</body>
</html>