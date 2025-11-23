@router.get("/patient/reports", dependencies=[Depends(role_required("patient"))])
async def get_my_reports(current_user: User = Depends(get_current_user)):
    return await report_service.get_reports_for_patient(current_user.id)
