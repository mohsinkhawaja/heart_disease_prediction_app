"""add doctor documents and verification status

Revision ID: d0b0bff2185a
Revises: ac0f05c05655
Create Date: 2025-09-02 19:52:33.445000

"""
from alembic import op
import sqlalchemy as sa
from sqlalchemy.sql import func


# revision identifiers, used by Alembic.
revision = 'd0b0bff2185a'
down_revision = 'ac0f05c05655'
branch_labels = None
depends_on = None


def upgrade() -> None:
    # Add verification columns to users table
    op.add_column('users', sa.Column('verification_status', sa.String(50), default='pending'))
    op.add_column('users', sa.Column('verification_notes', sa.Text(), nullable=True))
    op.add_column('users', sa.Column('verified_by', sa.Integer(), nullable=True))
    op.add_column('users', sa.Column('verified_at', sa.DateTime(), nullable=True))
    op.add_column('users', sa.Column('rejection_reason', sa.Text(), nullable=True))
    
    # Create doctor_documents table
    op.create_table('doctor_documents',
        sa.Column('id', sa.Integer(), nullable=False),
        sa.Column('doctor_id', sa.Integer(), nullable=False),
        sa.Column('document_type', sa.String(100), nullable=False),
        sa.Column('document_name', sa.String(255), nullable=False),
        sa.Column('file_path', sa.String(500), nullable=False),
        sa.Column('file_size', sa.Integer(), nullable=False),
        sa.Column('mime_type', sa.String(100), nullable=False),
        sa.Column('verification_status', sa.String(50), default='pending'),
        sa.Column('verification_notes', sa.Text(), nullable=True),
        sa.Column('verified_by', sa.Integer(), nullable=True),
        sa.Column('verified_at', sa.DateTime(), nullable=True),
        sa.Column('is_primary', sa.Boolean(), default=False),
        sa.Column('uploaded_at', sa.DateTime(), default=func.now()),
        sa.Column('updated_at', sa.DateTime(), default=func.now(), onupdate=func.now()),
        sa.PrimaryKeyConstraint('id'),
        sa.ForeignKeyConstraint(['doctor_id'], ['users.id'], ),
        sa.ForeignKeyConstraint(['verified_by'], ['users.id'], )
    )
    op.create_index(op.f('ix_doctor_documents_id'), 'doctor_documents', ['id'], unique=False)


def downgrade() -> None:
    # Drop doctor_documents table
    op.drop_index(op.f('ix_doctor_documents_id'), table_name='doctor_documents')
    op.drop_table('doctor_documents')
    
    # Remove verification columns from users table
    op.drop_column('users', 'verification_status')
    op.drop_column('users', 'verification_notes') 
    op.drop_column('users', 'verified_by')
    op.drop_column('users', 'verified_at')
    op.drop_column('users', 'rejection_reason')
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'd0b0bff2185a'
down_revision: Union[str, Sequence[str], None] = 'ac0f05c05655'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    pass


def downgrade() -> None:
    """Downgrade schema."""
    pass
