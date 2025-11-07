"""merge_branches

Revision ID: ac0f05c05655
Revises: 20250829_01
Create Date: 2025-09-02 19:48:03.712255

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'ac0f05c05655'
down_revision: Union[str, Sequence[str], None] = '20250829_01'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    pass


def downgrade() -> None:
    """Downgrade schema."""
    pass
