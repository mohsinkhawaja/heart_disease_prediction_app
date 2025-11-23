@router.get("/admin/users", dependencies=[Depends(role_required("admin"))])
async def list_all_users():
    return await admin_service.get_all_users()

@router.post("/admin/add_doctor", dependencies=[Depends(role_required("admin"))])
async def add_doctor(data: DoctorCreateSchema):
    return await admin_service.create_doctor(data)

@router.delete("/admin/remove_user/{user_id}", dependencies=[Depends(role_required("admin"))])
async def remove_user(user_id: int):
    return await admin_service.remove_user(user_id)

@router.get("/admin/logs", dependencies=[Depends(role_required("admin"))])
async def get_system_logs():
    return await admin_service.get_logs()
