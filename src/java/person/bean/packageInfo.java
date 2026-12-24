package person.bean;

import java.io.Serializable;
import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class packageInfo implements Serializable {
    private static final long serialVersionUID = 1L;

    private int packageId;
    private String packageName;
    private String packageType;
    private String tripLocation;
    private String description;
    private Date availabilityStart;
    private Date availabilityEnd;
    private Short durationDays;
    private Short durationNights;
    private BigDecimal pricePerPax;
    private Integer capacity;
    private String mealOption;
    private String imageUrl;
    private String packageStatus;
    private Integer createdByAdminId;
    private Integer createdByMarketerId;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    public int getPackageId() {
        return packageId;
    }

    public void setPackageId(int packageId) {
        this.packageId = packageId;
    }

    public String getPackageName() {
        return packageName;
    }

    public void setPackageName(String packageName) {
        this.packageName = packageName;
    }

    public String getPackageType() {
        return packageType;
    }

    public void setPackageType(String packageType) {
        this.packageType = packageType;
    }

    public String getTripLocation() {
        return tripLocation;
    }

    public void setTripLocation(String tripLocation) {
        this.tripLocation = tripLocation;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Date getAvailabilityStart() {
        return availabilityStart;
    }

    public void setAvailabilityStart(Date availabilityStart) {
        this.availabilityStart = availabilityStart;
    }

    public Date getAvailabilityEnd() {
        return availabilityEnd;
    }

    public void setAvailabilityEnd(Date availabilityEnd) {
        this.availabilityEnd = availabilityEnd;
    }

    public Short getDurationDays() {
        return durationDays;
    }

    public void setDurationDays(Short durationDays) {
        this.durationDays = durationDays;
    }

    public Short getDurationNights() {
        return durationNights;
    }

    public void setDurationNights(Short durationNights) {
        this.durationNights = durationNights;
    }

    public BigDecimal getPricePerPax() {
        return pricePerPax;
    }

    public void setPricePerPax(BigDecimal pricePerPax) {
        this.pricePerPax = pricePerPax;
    }

    public Integer getCapacity() {
        return capacity;
    }

    public void setCapacity(Integer capacity) {
        this.capacity = capacity;
    }

    public String getMealOption() {
        return mealOption;
    }

    public void setMealOption(String mealOption) {
        this.mealOption = mealOption;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public String getPackageStatus() {
        return packageStatus;
    }

    public void setPackageStatus(String packageStatus) {
        this.packageStatus = packageStatus;
    }

    public Integer getCreatedByAdminId() {
        return createdByAdminId;
    }

    public void setCreatedByAdminId(Integer createdByAdminId) {
        this.createdByAdminId = createdByAdminId;
    }

    public Integer getCreatedByMarketerId() {
        return createdByMarketerId;
    }

    public void setCreatedByMarketerId(Integer createdByMarketerId) {
        this.createdByMarketerId = createdByMarketerId;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Timestamp updatedAt) {
        this.updatedAt = updatedAt;
    }
}
