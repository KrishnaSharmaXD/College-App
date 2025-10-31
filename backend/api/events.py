from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime
from core.dependencies import get_db, get_current_user, get_current_teacher_user
from schemas import EventData, EventCreate, EventRSVPData, EventRSVPCreate
import models

router = APIRouter()

@router.get("", response_model=List[EventData])
def get_events(
    event_type: Optional[str] = None,
    featured_only: Optional[bool] = False,
    upcoming_only: Optional[bool] = True,
    skip: int = 0,
    limit: int = 50,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all events with filtering"""
    query = db.query(models.Event).filter(models.Event.is_active == True)

    if upcoming_only:
        query = query.filter(models.Event.start_date >= datetime.utcnow())
    if featured_only:
        query = query.filter(models.Event.is_featured == True)
    if event_type:
        query = query.filter(models.Event.event_type == event_type)

    events = query.order_by(models.Event.start_date.asc()).offset(skip).limit(limit).all()

    result = []
    for event in events:
        organizer = db.query(models.User).filter(models.User.id == event.organized_by).first()
        rsvp_count = db.query(models.EventRSVP).filter(models.EventRSVP.event_id == event.id).count()
        user_rsvp = db.query(models.EventRSVP).filter(
            models.EventRSVP.event_id == event.id,
            models.EventRSVP.user_id == current_user.id
        ).first()

        event_data = EventData(
            **event.__dict__,
            organizer_name=organizer.full_name if organizer else "Unknown",
            rsvp_count=rsvp_count,
            user_rsvp_status=user_rsvp.status if user_rsvp else None
        )
        result.append(event_data)

    return result

@router.get("/{event_id}", response_model=EventData)
def get_event_details(
    event_id: int,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get event details"""
    event = db.query(models.Event).filter(
        models.Event.id == event_id,
        models.Event.is_active == True
    ).first()

    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    organizer = db.query(models.User).filter(models.User.id == event.organized_by).first()
    rsvp_count = db.query(models.EventRSVP).filter(models.EventRSVP.event_id == event.id).count()
    user_rsvp = db.query(models.EventRSVP).filter(
        models.EventRSVP.event_id == event.id,
        models.EventRSVP.user_id == current_user.id
    ).first()

    return EventData(
        **event.__dict__,
        organizer_name=organizer.full_name if organizer else "Unknown",
        rsvp_count=rsvp_count,
        user_rsvp_status=user_rsvp.status if user_rsvp else None
    )

@router.post("", response_model=EventData)
def create_event(
    event: EventCreate,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Create new event"""
    new_event = models.Event(
        title=event.title,
        description=event.description,
        event_type=event.event_type,
        start_date=event.start_date,
        end_date=event.end_date,
        location=event.location,
        venue_details=event.venue_details,
        organizer_faculty=event.organizer_faculty,
        max_participants=event.max_participants,
        registration_deadline=event.registration_deadline,
        requirements=event.requirements,
        is_featured=event.is_featured,
        organized_by=current_user.id
    )

    db.add(new_event)
    db.commit()
    db.refresh(new_event)

    return EventData(
        **new_event.__dict__,
        organizer_name=current_user.full_name,
        rsvp_count=0,
        user_rsvp_status=None
    )

@router.post("/{event_id}/rsvp", response_model=EventRSVPData)
def rsvp_to_event(
    event_id: int,
    rsvp_data: EventRSVPCreate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """RSVP to event"""
    event = db.query(models.Event).filter(
        models.Event.id == event_id,
        models.Event.is_active == True
    ).first()

    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    if event.registration_deadline and datetime.utcnow() > event.registration_deadline:
        raise HTTPException(status_code=400, detail="Registration deadline has passed")

    existing_rsvp = db.query(models.EventRSVP).filter(
        models.EventRSVP.event_id == event_id,
        models.EventRSVP.user_id == current_user.id
    ).first()

    if existing_rsvp:
        existing_rsvp.status = rsvp_data.status
        existing_rsvp.notes = rsvp_data.notes
        existing_rsvp.rsvp_date = datetime.utcnow()
        db.commit()
        db.refresh(existing_rsvp)

        return EventRSVPData(
            **existing_rsvp.__dict__,
            user_name=current_user.full_name,
            user_email=current_user.email
        )
    else:
        new_rsvp = models.EventRSVP(
            event_id=event_id,
            user_id=current_user.id,
            status=rsvp_data.status,
            notes=rsvp_data.notes
        )

        db.add(new_rsvp)
        db.commit()
        db.refresh(new_rsvp)

        return EventRSVPData(
            **new_rsvp.__dict__,
            user_name=current_user.full_name,
            user_email=current_user.email
        )

# TEACHER EVENT MANAGEMENT
@router.get("/teacher/events", response_model=List[EventData])
def get_teacher_events(
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Get teacher's organized events"""
    events = db.query(models.Event).filter(
        models.Event.organized_by == current_user.id,
        models.Event.is_active == True
    ).order_by(models.Event.start_date.desc()).all()

    result = []
    for event in events:
        rsvp_count = db.query(models.EventRSVP).filter(models.EventRSVP.event_id == event.id).count()
        event_data = EventData(
            **event.__dict__,
            organizer_name=current_user.full_name,
            rsvp_count=rsvp_count,
            user_rsvp_status=None
        )
        result.append(event_data)

    return result

@router.put("/{event_id}", response_model=EventData)
def update_event(
    event_id: int,
    event_update: EventCreate,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Update event"""
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    if event.organized_by != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized to update this event")

    # Update event fields
    for field, value in event_update.dict(exclude_unset=True).items():
        setattr(event, field, value)
    
    event.updated_at = datetime.utcnow()

    db.commit()
    db.refresh(event)

    rsvp_count = db.query(models.EventRSVP).filter(models.EventRSVP.event_id == event.id).count()

    return EventData(
        **event.__dict__,
        organizer_name=current_user.full_name,
        rsvp_count=rsvp_count,
        user_rsvp_status=None
    )

@router.delete("/{event_id}")
def delete_event(
    event_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Delete event"""
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    if event.organized_by != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized to delete this event")

    db.query(models.EventRSVP).filter(models.EventRSVP.event_id == event_id).delete()
    db.delete(event)
    db.commit()
    return {"message": "Event deleted successfully"}

@router.get("/{event_id}/analytics")
def get_event_analytics(
    event_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Get event analytics"""
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    if event.organized_by != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized to view analytics")

    total_rsvps = db.query(models.EventRSVP).filter(models.EventRSVP.event_id == event_id).count()
    attending = db.query(models.EventRSVP).filter(
        models.EventRSVP.event_id == event_id,
        models.EventRSVP.status == "attending"
    ).count()
    maybe = db.query(models.EventRSVP).filter(
        models.EventRSVP.event_id == event_id,
        models.EventRSVP.status == "maybe"
    ).count()
    not_attending = db.query(models.EventRSVP).filter(
        models.EventRSVP.event_id == event_id,
        models.EventRSVP.status == "not_attending"
    ).count()

    return {
        'event_id': event_id,
        'event_title': event.title,
        'total_rsvps': total_rsvps,
        'attending_count': attending,
        'maybe_count': maybe,
        'not_attending_count': not_attending,
        'max_participants': event.max_participants,
        'registration_deadline': event.registration_deadline.isoformat() if event.registration_deadline else None,
    }

@router.get("/{event_id}/rsvps", response_model=List[EventRSVPData])
def get_event_rsvps(
    event_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Get event RSVPs"""
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    if event.organized_by != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized to view RSVPs")

    rsvps = db.query(models.EventRSVP).filter(models.EventRSVP.event_id == event_id).all()

    result = []
    for rsvp in rsvps:
        user = db.query(models.User).filter(models.User.id == rsvp.user_id).first()
        rsvp_data = EventRSVPData(
            **rsvp.__dict__,
            user_name=user.full_name if user else "Unknown",
            user_email=user.email if user else "Unknown"
        )
        result.append(rsvp_data)

    return result

@router.patch("/{event_id}/toggle-status")
def toggle_event_status(
    event_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Toggle event active status"""
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    if event.organized_by != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized to modify this event")

    event.is_active = not event.is_active
    event.updated_at = datetime.utcnow()
    db.commit()

    return {
        "message": f"Event {'activated' if event.is_active else 'deactivated'} successfully",
        "is_active": event.is_active
    }

@router.patch("/{event_id}/toggle-featured")
def toggle_featured_status(
    event_id: int,
    current_user: models.User = Depends(get_current_teacher_user),
    db: Session = Depends(get_db)
):
    """Toggle event featured status"""
    event = db.query(models.Event).filter(models.Event.id == event_id).first()
    if not event:
        raise HTTPException(status_code=404, detail="Event not found")

    if event.organized_by != current_user.id:
        raise HTTPException(status_code=403, detail="Not authorized to modify this event")

    event.is_featured = not event.is_featured
    event.updated_at = datetime.utcnow()
    db.commit()

    return {
        "message": f"Event {'featured' if event.is_featured else 'unfeatured'} successfully",
        "is_featured": event.is_featured
    }
