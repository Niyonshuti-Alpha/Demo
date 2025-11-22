package com.example.demo.repository;


import com.example.demo.model.Enrollment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

@Repository
public interface EnrollmentRepository extends JpaRepository<Enrollment, Long> {
    
    // Find enrollments by student ID
    List<Enrollment> findByStudentId(Long studentId);
    
    // Find enrollments by course ID
    List<Enrollment> findByCourseId(Long courseId);
}