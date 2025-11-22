package com.example.demo.service;

import com.example.demo.model.Enrollment;
import com.example.demo.repository.EnrollmentRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class EnrollmentService {

    @Autowired
    private EnrollmentRepository enrollmentRepository;

    public Enrollment saveEnrollment(Enrollment enrollment) {
        return enrollmentRepository.save(enrollment);
    }

    public List<Enrollment> getAllEnrollments() {
        return enrollmentRepository.findAll();
    }

    public Optional<Enrollment> getEnrollmentById(Long id) {
        return enrollmentRepository.findById(id);
    }

    public void deleteEnrollment(Long id) {
        enrollmentRepository.deleteById(id);
    }
 // Add these methods to your EnrollmentService.java

 // Get enrollments by student ID
 public List<Enrollment> getEnrollmentsByStudentId(Long studentId) {
     return enrollmentRepository.findByStudentId(studentId);
 }

 // Get enrollments by course ID
 public List<Enrollment> getEnrollmentsByCourseId(Long courseId) {
     return enrollmentRepository.findByCourseId(courseId);
 }

	
}
