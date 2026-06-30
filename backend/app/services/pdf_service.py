"""
PDF report generation service for ECG analysis reports
"""
from reportlab.lib.pagesizes import letter, A4
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Image, Table, TableStyle, PageBreak
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import inch
from reportlab.lib.colors import HexColor, black, white, blue, red, green
from reportlab.lib import colors
from reportlab.graphics.shapes import Drawing, Rect, String
from reportlab.graphics.charts.lineplots import LinePlot
from reportlab.graphics.charts.legends import Legend

import os
from datetime import datetime
from typing import Dict, Any, Optional
import base64
import io

from app.core.config import settings
from app.models.ecg_record import ECGRecord
from app.models.user import User
from app.services.storage_service import get_storage

class PDFService:
    """Service for generating PDF reports"""

    def __init__(self):
        self.styles = getSampleStyleSheet()
        self.report_dir = settings.REPORTS_DIR
        self.storage = get_storage()
        if self.storage.backend == "local":
            os.makedirs(self.report_dir, exist_ok=True)
        
        # Custom styles
        self.title_style = ParagraphStyle(
            'CustomTitle',
            parent=self.styles['Heading1'],
            fontSize=18,
            spaceAfter=30,
            textColor=HexColor('#2C3E50')
        )
        
        self.heading_style = ParagraphStyle(
            'CustomHeading',
            parent=self.styles['Heading2'],
            fontSize=14,
            spaceAfter=12,
            spaceBefore=12,
            textColor=HexColor('#34495E')
        )
        
        self.body_style = ParagraphStyle(
            'CustomBody',
            parent=self.styles['Normal'],
            fontSize=10,
            spaceAfter=6,
            alignment=0
        )
    
    async def generate_ecg_report(
        self, 
        ecg_record: ECGRecord, 
        options: Dict[str, Any]
    ) -> str:
        """Generate comprehensive ECG analysis report"""
        
        try:
            # Generate filename / storage key
            timestamp = datetime.utcnow().strftime("%Y%m%d_%H%M%S")
            filename = f"ECG_Report_{ecg_record.id}_{timestamp}.pdf"
            key = os.path.join(self.report_dir, filename).replace("\\", "/")

            # Build into an in-memory buffer; reportlab accepts a file-like
            # object just as happily as a path, and this lets the same code
            # work whether the final bytes land on local disk or in R2.
            buffer = io.BytesIO()
            doc = SimpleDocTemplate(
                buffer,
                pagesize=A4,
                rightMargin=72,
                leftMargin=72,
                topMargin=72,
                bottomMargin=18
            )

            # Build content
            story = []

            # Header
            await self._add_header(story, ecg_record)

            # Patient Information
            await self._add_patient_info(story, ecg_record, options)

            # ECG Analysis Results
            if options.get('include_ai_analysis', True):
                await self._add_ai_analysis(story, ecg_record, options)

            # Doctor Review
            if options.get('include_doctor_review', True) and ecg_record.is_reviewed:
                await self._add_doctor_review(story, ecg_record)

            # Recommendations
            if options.get('include_recommendations', True):
                await self._add_recommendations(story, ecg_record)

            # ECG Image
            await self._add_ecg_image(story, ecg_record)

            # Footer
            await self._add_footer(story, ecg_record)

            # Build PDF
            doc.build(story)

            self.storage.save_bytes(buffer.getvalue(), key)

            return key

        except Exception as e:
            raise Exception(f"Error generating PDF report: {str(e)}")
    
    async def _add_header(self, story: list, ecg_record: ECGRecord):
        """Add report header"""
        
        # Title
        title = Paragraph(
            "ECG Analysis Report",
            self.title_style
        )
        story.append(title)
        
        # Report information table
        # Report information table - rearranged for 2 rows, multi-column
        report_data = [
            [
                "Report ID:", f"ECG-{ecg_record.id:06d}",
                "Generated:", datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S UTC")
            ],
            [
                "Analysis Date:", ecg_record.created_at.strftime("%Y-%m-%d %H:%M:%S"),
                "Status:", ecg_record.report_status.title()
            ]
        ]
        
        # 4 Columns: Label, Value, Label, Value
        # Total width approx 7 inches available (A4 width 8.27 - 1.0(L margin) - 0.25(R margin approx)?)
        # Margins are 72 (1 inch) L/R. Usable width = 8.27 - 2 = 6.27 inch.
        col_widths = [1.0*inch, 2.0*inch, 1.0*inch, 2.1*inch]
        
        info_table = Table(report_data, colWidths=col_widths)
        info_table.setStyle(TableStyle([
            ('FONTNAME', (0, 0), (-1, -1), 'Helvetica'),
            ('FONTSIZE', (0, 0), (-1, -1), 10),
            
            # Align labels RIGHT, Values LEFT
            ('ALIGN', (0, 0), (0, -1), 'RIGHT'), # Col 0 Labels
            ('ALIGN', (1, 0), (1, -1), 'LEFT'),  # Col 1 Values
            ('ALIGN', (2, 0), (2, -1), 'RIGHT'), # Col 2 Labels
            ('ALIGN', (3, 0), (3, -1), 'LEFT'),  # Col 3 Values
            
            ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
            ('BOTTOMPADDING', (0, 0), (-1, -1), 6),
            ('FONTNAME', (0, 0), (0, -1), 'Helvetica-Bold'), # Bold first col labels
            ('FONTNAME', (2, 0), (2, -1), 'Helvetica-Bold'), # Bold third col labels
            ('TEXTCOLOR', (0, 0), (0, -1), HexColor('#34495E')), # Darker labels
            ('TEXTCOLOR', (2, 0), (2, -1), HexColor('#34495E')),
        ]))
        
        story.append(info_table)
        story.append(Spacer(1, 20))
    
    async def _add_patient_info(self, story: list, ecg_record: ECGRecord, options: Dict[str, Any]):
        """Add patient information section"""
        
        # Section heading
        heading = Paragraph("Patient Information", self.heading_style)
        story.append(heading)
        
        patient = ecg_record.patient
        
        # Overrides
        name_override = options.get('patient_name_override')
        age_override = options.get('age_override')
        gender_override = options.get('gender_override')
        
        # Prepare data values
        p_name = name_override or patient.full_name
        p_email = patient.email
        p_age = f"{age_override} years" if age_override is not None else (f"{patient.age} years" if patient.age else "Not specified")
        p_gender = gender_override or patient.gender or "Not specified"
        p_blood = patient.blood_type or "Not specified"

        # Row 1: Name and Email
        row1_data = [
            ["Name:", p_name, "Email:", p_email]
        ]
        # Cols: Label(0.8), Value(2.2), Label(0.8), Value(2.2) -> 6.0 inch
        t1_widths = [0.8*inch, 2.2*inch, 0.8*inch, 2.2*inch]
        
        table1 = Table(row1_data, colWidths=t1_widths)
        table1.setStyle(TableStyle([
            ('FONTNAME', (0, 0), (-1, -1), 'Helvetica'),
            ('FONTSIZE', (0, 0), (-1, -1), 10),
            ('ALIGN', (0, 0), (0, -1), 'RIGHT'),
            ('ALIGN', (1, 0), (1, -1), 'LEFT'),
            ('ALIGN', (2, 0), (2, -1), 'RIGHT'),
            ('ALIGN', (3, 0), (3, -1), 'LEFT'),
            ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
            ('FONTNAME', (0, 0), (0, -1), 'Helvetica-Bold'),
            ('FONTNAME', (2, 0), (2, -1), 'Helvetica-Bold'),
        ]))
        story.append(table1)
        
        # Row 2: Age, Gender, Blood Type
        row2_data = [
            ["Age:", p_age, "Gender:", p_gender, "Blood Type:", p_blood]
        ]
        # Cols: L(0.6), V(1.0), L(0.8), V(1.0), L(1.0), V(1.0) -> 5.4 inch
        t2_widths = [0.6*inch, 1.2*inch, 0.8*inch, 1.2*inch, 1.0*inch, 1.2*inch]
        
        table2 = Table(row2_data, colWidths=t2_widths)
        table2.setStyle(TableStyle([
            ('FONTNAME', (0, 0), (-1, -1), 'Helvetica'),
            ('FONTSIZE', (0, 0), (-1, -1), 10),
            
            ('ALIGN', (0, 0), (0, -1), 'RIGHT'),
            ('ALIGN', (1, 0), (1, -1), 'LEFT'),
            ('ALIGN', (2, 0), (2, -1), 'RIGHT'),
            ('ALIGN', (3, 0), (3, -1), 'LEFT'),
            ('ALIGN', (4, 0), (4, -1), 'RIGHT'),
            ('ALIGN', (5, 0), (5, -1), 'LEFT'),
            
            ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
            # Bold all labels (Cols 0, 2, 4)
            ('FONTNAME', (0, 0), (0, -1), 'Helvetica-Bold'),
            ('FONTNAME', (2, 0), (2, -1), 'Helvetica-Bold'),
            ('FONTNAME', (4, 0), (4, -1), 'Helvetica-Bold'),
        ]))
        story.append(table2)
        
        # Additional Info (Vertical List)
        report_date_override = options.get('report_date')
        additional_info = options.get('additional_info')
        
        extra_data = []
        if report_date_override:
            extra_data.append(["Report Date:", report_date_override])
        if patient.medical_history:
            extra_data.append(["Medical History:", patient.medical_history])
        if ecg_record.symptoms:
            extra_data.append(["Reported Symptoms:", ecg_record.symptoms])
        if ecg_record.patient_notes:
            extra_data.append(["Patient Notes:", ecg_record.patient_notes])
        if additional_info:
            extra_data.append(["Additional Info:", additional_info])
            
        if extra_data:
            # Full width vertical list
            extra_table = Table(extra_data, colWidths=[2*inch, 4*inch])
            extra_table.setStyle(TableStyle([
                ('FONTNAME', (0, 0), (-1, -1), 'Helvetica'),
                ('FONTSIZE', (0, 0), (-1, -1), 10),
                ('ALIGN', (0, 0), (0, -1), 'RIGHT'),
                ('ALIGN', (1, 0), (1, -1), 'LEFT'),
                ('VALIGN', (0, 0), (-1, -1), 'TOP'),
                ('BOTTOMPADDING', (0, 0), (-1, -1), 6),
                ('FONTNAME', (0, 0), (0, -1), 'Helvetica-Bold'),
            ]))
            story.append(Spacer(1, 4))
            story.append(extra_table)
        story.append(Spacer(1, 20))
    
    async def _add_ai_analysis(self, story: list, ecg_record: ECGRecord, options: Dict[str, Any]):
        """Add AI analysis results section"""
        
        if not ecg_record.ai_prediction:
            return
        
        # Section heading
        heading = Paragraph("AI Analysis Results", self.heading_style)
        story.append(heading)
        
        # Primary prediction
        prediction_text = f"<b>Primary Prediction:</b> {ecg_record.ai_prediction}"
        if ecg_record.confidence_score:
            prediction_text += f" (Confidence: {ecg_record.confidence_score:.1%})"
        
        story.append(Paragraph(prediction_text, self.body_style))
        story.append(Spacer(1, 10))
        
        # Processing time
        if ecg_record.processing_time:
            processing_text = f"<b>Processing Time:</b> {ecg_record.processing_time:.2f} seconds"
            story.append(Paragraph(processing_text, self.body_style))
        
        # Analysis details
        if ecg_record.analysis_details:
            details = ecg_record.analysis_details
            
            # Top predictions
            if 'top_predictions' in details:
                story.append(Spacer(1, 10))
                story.append(Paragraph("<b>Alternative Predictions:</b>", self.body_style))
                
                for pred in details['top_predictions'][:3]:
                    pred_text = f"• {pred.get('condition', 'Unknown')}: {pred.get('probability', 0):.1%}"
                    story.append(Paragraph(pred_text, self.body_style))
            
            # Quality assessment
            if 'image_quality' in details:
                quality = details['image_quality']
                quality_text = f"<b>Image Quality Score:</b> {quality.get('quality_score', 0):.0f}/100"
                story.append(Spacer(1, 10))
                story.append(Paragraph(quality_text, self.body_style))
        
        # Enhanced extra metrics / derived insights if requested
        if options.get('enhanced'):
            try:
                heading = Paragraph("Enhanced Insights", self.heading_style)
                story.append(heading)
                extra_lines = []
                if ecg_record.confidence_score:
                    confidence_pct = ecg_record.confidence_score * 100
                    extra_lines.append(f"Confidence Percentile: {confidence_pct:.2f}%")
                # Add derived risk score if method available
                if hasattr(ecg_record, 'calculate_risk_score'):
                    risk = ecg_record.calculate_risk_score()
                    extra_lines.append(f"Computed Risk Score: {risk:.1f}/100")
                if ecg_record.priority_level:
                    extra_lines.append(f"Triage Priority: {ecg_record.priority_level.title()}")
                if ecg_record.requires_immediate_attention:
                    extra_lines.append("Immediate Attention Flag: TRUE")
                if extra_lines:
                    for l in extra_lines:
                        story.append(Paragraph(f"• {l}", self.body_style))
                story.append(Spacer(1, 10))
            except Exception:
                pass
        story.append(Spacer(1, 20))
    
    async def _add_doctor_review(self, story: list, ecg_record: ECGRecord):
        """Add doctor review section"""
        
        # Section heading
        heading = Paragraph("Doctor Review", self.heading_style)
        story.append(heading)
        
        # Doctor information
        if ecg_record.reviewed_by:
            doctor = ecg_record.reviewed_by
            doctor_info = f"<b>Reviewed by:</b> {doctor.display_name}"
            if ecg_record.review_timestamp:
                doctor_info += f" on {ecg_record.review_timestamp.strftime('%Y-%m-%d %H:%M:%S')}"
            story.append(Paragraph(doctor_info, self.body_style))
            story.append(Spacer(1, 10))
        
        # Diagnosis
        if ecg_record.doctor_diagnosis:
            diagnosis_text = f"<b>Diagnosis:</b><br/>{ecg_record.doctor_diagnosis}"
            story.append(Paragraph(diagnosis_text, self.body_style))
            story.append(Spacer(1, 10))
        
        # Comments
        if ecg_record.doctor_comments:
            comments_text = f"<b>Comments:</b><br/>{ecg_record.doctor_comments}"
            story.append(Paragraph(comments_text, self.body_style))
            story.append(Spacer(1, 10))
        
        # Recommendations
        if ecg_record.doctor_recommendations:
            recommendations_text = f"<b>Recommendations:</b><br/>{ecg_record.doctor_recommendations}"
            story.append(Paragraph(recommendations_text, self.body_style))
        
        story.append(Spacer(1, 20))
    
    async def _add_recommendations(self, story: list, ecg_record: ECGRecord):
        """Add recommendations section"""
        
        # Section heading
        heading = Paragraph("Recommendations", self.heading_style)
        story.append(heading)
        
        recommendations = []
        
        # Add doctor recommendations if available
        if ecg_record.doctor_recommendations:
            recommendations.append(ecg_record.doctor_recommendations)
        
        # Add AI recommendations if available
        if ecg_record.analysis_details and 'recommendations' in ecg_record.analysis_details:
            ai_recommendations = ecg_record.analysis_details['recommendations']
            if isinstance(ai_recommendations, list):
                recommendations.extend(ai_recommendations)
        
        # General recommendations
        if not recommendations:
            recommendations = [
                "Follow up with your healthcare provider for proper medical evaluation",
                "This report is for informational purposes only and should not replace professional medical advice",
                "Contact emergency services if experiencing chest pain, shortness of breath, or other serious symptoms"
            ]
        
        for i, rec in enumerate(recommendations, 1):
            rec_text = f"{i}. {rec}"
            story.append(Paragraph(rec_text, self.body_style))
        
        story.append(Spacer(1, 20))
    
    async def _add_ecg_image(self, story: list, ecg_record: ECGRecord):
        """Add ECG image to report"""
        
        try:
            if self.storage.exists(ecg_record.file_path):
                # Section heading
                heading = Paragraph("ECG Recording", self.heading_style)
                story.append(heading)

                # Add image
                img = Image(io.BytesIO(self.storage.read(ecg_record.file_path)))
                
                # Scale image to fit page
                img_width, img_height = img.imageWidth, img.imageHeight
                max_width = 6 * inch
                max_height = 4 * inch
                
                # Calculate scaling factor
                scale_x = max_width / img_width
                scale_y = max_height / img_height
                scale = min(scale_x, scale_y)
                
                img.drawWidth = img_width * scale
                img.drawHeight = img_height * scale
                
                story.append(img)
                story.append(Spacer(1, 10))
                
                # Image details
                details_text = f"<b>Original Filename:</b> {ecg_record.original_filename}<br/>"
                details_text += f"<b>Upload Date:</b> {ecg_record.upload_timestamp.strftime('%Y-%m-%d %H:%M:%S')}<br/>"
                if ecg_record.file_size:
                    details_text += f"<b>File Size:</b> {ecg_record.file_size / 1024:.1f} KB"
                
                story.append(Paragraph(details_text, self.body_style))
                
        except Exception as e:
            # If image can't be added, add a note
            error_text = f"<i>ECG image could not be included in this report: {str(e)}</i>"
            story.append(Paragraph(error_text, self.body_style))
        
        story.append(Spacer(1, 20))
    
    async def _add_footer(self, story: list, ecg_record: ECGRecord):
        """Add report footer"""
        
        # Disclaimer
        disclaimer_text = """
        <b>IMPORTANT DISCLAIMER:</b><br/>
        This ECG analysis report is generated by an AI-assisted system and is intended for screening purposes only. 
        The results should not be used as the sole basis for medical diagnosis or treatment decisions. 
        Always consult with a qualified healthcare professional for proper medical evaluation and treatment. 
        In case of emergency symptoms, seek immediate medical attention.
        """
        
        disclaimer_style = ParagraphStyle(
            'Disclaimer',
            parent=self.body_style,
            fontSize=8,
            textColor=HexColor('#7F8C8D'),
            borderColor=HexColor('#BDC3C7'),
            borderWidth=1,
            borderPadding=10,
            spaceBefore=20
        )
        
        story.append(Paragraph(disclaimer_text, disclaimer_style))
        
        # Report metadata
        metadata_text = f"""
        <br/>
        Report generated by ECG Analysis System v1.0<br/>
        Generation Time: {datetime.utcnow().strftime('%Y-%m-%d %H:%M:%S UTC')}<br/>
        Report ID: ECG-{ecg_record.id:06d}
        """
        
        metadata_style = ParagraphStyle(
            'Metadata',
            parent=self.body_style,
            fontSize=8,
            textColor=HexColor('#95A5A6'),
            alignment=2  # Right align
        )
        
        story.append(Paragraph(metadata_text, metadata_style))
    
    async def generate_prescription_report(
        self, 
        prescription, 
        options: Dict[str, Any] = None
    ) -> str:
        """Generate prescription PDF report"""
        
        try:
            # Generate filename / storage key
            timestamp = datetime.utcnow().strftime("%Y%m%d_%H%M%S")
            filename = f"Prescription_{prescription.id}_{timestamp}.pdf"
            key = os.path.join(self.report_dir, filename).replace("\\", "/")

            # Create PDF document into an in-memory buffer (see generate_ecg_report
            # for why: works uniformly whether bytes end up on disk or in R2)
            buffer = io.BytesIO()
            doc = SimpleDocTemplate(buffer, pagesize=A4)
            story = []
            
            # Title
            title = Paragraph("Medical Prescription", self.title_style)
            story.append(title)
            story.append(Spacer(1, 20))
            
            # Doctor information
            doctor = prescription.doctor
            doctor_info = f"""
            <b>Dr. {doctor.full_name}</b><br/>
            {doctor.specialization}<br/>
            License: {doctor.license_number}<br/>
            Experience: {doctor.years_experience} years
            """
            story.append(Paragraph(doctor_info, self.body_style))
            story.append(Spacer(1, 20))
            
            # Patient information
            patient = prescription.patient
            patient_info = f"""
            <b>Patient:</b> {patient.full_name}<br/>
            <b>Age:</b> {patient.age}<br/>
            <b>Date:</b> {prescription.created_at.strftime('%Y-%m-%d')}
            """
            story.append(Paragraph(patient_info, self.body_style))
            story.append(Spacer(1, 20))
            
            # Diagnosis
            diagnosis_text = f"<b>Diagnosis:</b><br/>{prescription.diagnosis}"
            story.append(Paragraph(diagnosis_text, self.body_style))
            story.append(Spacer(1, 15))
            
            # Medications
            if prescription.medications:
                story.append(Paragraph("<b>Prescribed Medications:</b>", self.heading_style))
                
                for i, med in enumerate(prescription.medications, 1):
                    if isinstance(med, dict):
                        med_text = f"{i}. <b>{med.get('name', 'Unknown')}</b><br/>"
                        med_text += f"   Dosage: {med.get('dosage', 'As directed')}<br/>"
                        med_text += f"   Frequency: {med.get('frequency', 'As directed')}<br/>"
                        med_text += f"   Duration: {med.get('duration', 'As directed')}"
                        if med.get('instructions'):
                            med_text += f"<br/>   Instructions: {med['instructions']}"
                    else:
                        med_text = f"{i}. {str(med)}"
                    
                    story.append(Paragraph(med_text, self.body_style))
                    story.append(Spacer(1, 10))
            
            # Instructions
            if prescription.instructions:
                story.append(Paragraph("<b>Instructions:</b>", self.heading_style))
                story.append(Paragraph(prescription.instructions, self.body_style))
                story.append(Spacer(1, 15))
            
            # Recommendations
            if prescription.lifestyle_recommendations:
                story.append(Paragraph("<b>Lifestyle Recommendations:</b>", self.heading_style))
                story.append(Paragraph(prescription.lifestyle_recommendations, self.body_style))
                story.append(Spacer(1, 15))
            
            # Follow-up
            if prescription.follow_up_date:
                follow_up_text = f"<b>Follow-up Date:</b> {prescription.follow_up_date.strftime('%Y-%m-%d')}"
                story.append(Paragraph(follow_up_text, self.body_style))
            
            # Doctor signature placeholder
            story.append(Spacer(1, 40))
            signature_text = """
            <br/><br/>
            ________________________<br/>
            Dr. {}<br/>
            Digital Signature
            """.format(doctor.full_name)
            
            story.append(Paragraph(signature_text, self.body_style))

            # Build PDF
            doc.build(story)

            self.storage.save_bytes(buffer.getvalue(), key)

            return key

        except Exception as e:
            raise Exception(f"Error generating prescription PDF: {str(e)}")
