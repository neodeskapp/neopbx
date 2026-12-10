//go:build windows

package faxprinter

import (
	"errors"
	"fmt"
	"unsafe"

	"golang.org/x/sys/windows"
)

// The Windows print spooler's own interface (winspool.drv), for what
// PowerShell's print cmdlets cannot do with an account's own rights: hold
// and release the account's jobs, and delete its printer.

var (
	winspool          = windows.NewLazySystemDLL("winspool.drv")
	procOpenPrinter   = winspool.NewProc("OpenPrinterW")
	procClosePrinter  = winspool.NewProc("ClosePrinter")
	procDeletePrinter = winspool.NewProc("DeletePrinter")
	procEnumJobs      = winspool.NewProc("EnumJobsW")
	procGetJob        = winspool.NewProc("GetJobW")
	procSetJob        = winspool.NewProc("SetJobW")
	procGetPrinter    = winspool.NewProc("GetPrinterW")
	procSetPrinter    = winspool.NewProc("SetPrinterW")
)

// The access rights of a printer handle.
const (
	printerAccessAdminister = 0x4
	printerAccessUse        = 0x8
	accessDelete            = 0x10000
)

// The commands of SetJob without a structure.
const (
	jobControlPause  = 1
	jobControlResume = 2
	jobControlDelete = 5
)

// The job states the queue needs.
const (
	jobStatusPaused   = 0x1
	jobStatusError    = 0x2
	jobStatusDeleting = 0x4
	jobStatusSpooling = 0x8
	jobStatusPrinting = 0x10
	jobStatusPrinted  = 0x80
	jobStatusDeleted  = 0x100
)

type printerDefaults struct {
	Datatype      *uint16
	DevMode       uintptr
	DesiredAccess uint32
}

// jobInfo2 is JOB_INFO_2W.
type jobInfo2 struct {
	JobID              uint32
	PrinterName        *uint16
	MachineName        *uint16
	UserName           *uint16
	Document           *uint16
	NotifyName         *uint16
	Datatype           *uint16
	PrintProcessor     *uint16
	Parameters         *uint16
	DriverName         *uint16
	DevMode            uintptr
	StatusText         *uint16
	SecurityDescriptor uintptr
	Status             uint32
	Priority           uint32
	Position           uint32
	StartTime          uint32
	UntilTime          uint32
	TotalPages         uint32
	Size               uint32
	Submitted          windows.Systemtime
	Time               uint32
	PagesPrinted       uint32
}

// printerInfo2 is PRINTER_INFO_2W.
type printerInfo2 struct {
	ServerName         *uint16
	PrinterName        *uint16
	ShareName          *uint16
	PortName           *uint16
	DriverName         *uint16
	Comment            *uint16
	Location           *uint16
	DevMode            uintptr
	SepFile            *uint16
	PrintProcessor     *uint16
	Datatype           *uint16
	Parameters         *uint16
	SecurityDescriptor uintptr
	Attributes         uint32
	Priority           uint32
	DefaultPriority    uint32
	StartTime          uint32
	UntilTime          uint32
	Status             uint32
	Jobs               uint32
	AveragePPM         uint32
}

// SpoolJob is a job in a printer's queue.
type SpoolJob struct {
	ID        uint32 `json:"id"`
	Document  string `json:"document"`
	User      string `json:"user"`
	Status    uint32 `json:"status"`
	StartTime uint32 `json:"start"`
	UntilTime uint32 `json:"until"`
	Position  uint32 `json:"position"`
	Pages     uint32 `json:"pages"`
	Size      uint32 `json:"size"`
}

// spoolPrinter is an open printer handle.
type spoolPrinter struct{ h windows.Handle }

func openSpoolPrinter(name string, access uint32) (*spoolPrinter, error) {
	n, err := windows.UTF16PtrFromString(name)
	if err != nil {
		return nil, err
	}
	d := printerDefaults{DesiredAccess: access}
	var h windows.Handle
	r, _, e := procOpenPrinter.Call(uintptr(unsafe.Pointer(n)), uintptr(unsafe.Pointer(&h)), uintptr(unsafe.Pointer(&d)))
	if r == 0 {
		return nil, fmt.Errorf("faxprinter: open %q: %w", name, e)
	}
	return &spoolPrinter{h}, nil
}

func (p *spoolPrinter) Close() { procClosePrinter.Call(uintptr(p.h)) }

// call runs a winspool function that fills a buffer it sizes itself.
func sized(f func(buf *byte, size uint32, needed *uint32) (uintptr, error)) ([]byte, error) {
	var needed uint32
	buf := make([]byte, 4096)
	for range 4 {
		r, err := f(&buf[0], uint32(len(buf)), &needed)
		if r != 0 {
			return buf, nil
		}
		if !errors.Is(err, windows.ERROR_INSUFFICIENT_BUFFER) {
			return nil, err
		}
		buf = make([]byte, needed+256)
	}
	return nil, errors.New("faxprinter: the spooler's answer keeps growing")
}

// Jobs lists the printer's jobs in the order they print.
func (p *spoolPrinter) Jobs() ([]SpoolJob, error) {
	var count uint32
	buf, err := sized(func(b *byte, size uint32, needed *uint32) (uintptr, error) {
		r, _, e := procEnumJobs.Call(uintptr(p.h), 0, 0xFFFF, 2, uintptr(unsafe.Pointer(b)), uintptr(size), uintptr(unsafe.Pointer(needed)), uintptr(unsafe.Pointer(&count)))
		return r, e
	})
	if err != nil {
		return nil, fmt.Errorf("faxprinter: the jobs: %w", err)
	}
	infos := unsafe.Slice((*jobInfo2)(unsafe.Pointer(&buf[0])), count)
	out := make([]SpoolJob, 0, count)
	for _, j := range infos {
		out = append(out, SpoolJob{ID: j.JobID, Document: windows.UTF16PtrToString(j.Document), User: windows.UTF16PtrToString(j.UserName),
			Status: j.Status, StartTime: j.StartTime, UntilTime: j.UntilTime, Position: j.Position, Pages: j.TotalPages, Size: j.Size})
	}
	return out, nil
}

// SetJobTimes sets the hours a job may print in, in minutes after midnight UTC (0 and 0: any time).
func (p *spoolPrinter) SetJobTimes(id, start, until uint32) error {
	buf, err := sized(func(b *byte, size uint32, needed *uint32) (uintptr, error) {
		r, _, e := procGetJob.Call(uintptr(p.h), uintptr(id), 2, uintptr(unsafe.Pointer(b)), uintptr(size), uintptr(unsafe.Pointer(needed)))
		return r, e
	})
	if err != nil {
		return fmt.Errorf("faxprinter: job %d: %w", id, err)
	}
	j := (*jobInfo2)(unsafe.Pointer(&buf[0]))
	j.StartTime, j.UntilTime = start, until
	// The spooler sets a job's place and state itself
	j.Position, j.Status, j.StatusText = 0, 0, nil
	r, _, e := procSetJob.Call(uintptr(p.h), uintptr(id), 2, uintptr(unsafe.Pointer(j)), 0)
	if r == 0 {
		return fmt.Errorf("faxprinter: job %d: %w", id, e)
	}
	return nil
}

// ControlJob pauses, resumes or deletes a job.
func (p *spoolPrinter) ControlJob(id, command uint32) error {
	r, _, e := procSetJob.Call(uintptr(p.h), uintptr(id), 0, 0, uintptr(command))
	if r == 0 {
		return fmt.Errorf("faxprinter: job %d: %w", id, e)
	}
	return nil
}

// SetPrinterTimes sets the hours the printer prints in (it needs the right to manage the printer).
func (p *spoolPrinter) SetPrinterTimes(start, until uint32) error {
	buf, err := sized(func(b *byte, size uint32, needed *uint32) (uintptr, error) {
		r, _, e := procGetPrinter.Call(uintptr(p.h), 2, uintptr(unsafe.Pointer(b)), uintptr(size), uintptr(unsafe.Pointer(needed)))
		return r, e
	})
	if err != nil {
		return fmt.Errorf("faxprinter: the printer: %w", err)
	}
	pi := (*printerInfo2)(unsafe.Pointer(&buf[0]))
	pi.StartTime, pi.UntilTime = start, until
	// Leave the security descriptor as it is
	pi.SecurityDescriptor = 0
	r, _, e := procSetPrinter.Call(uintptr(p.h), 2, uintptr(unsafe.Pointer(pi)), 0)
	if r == 0 {
		return fmt.Errorf("faxprinter: the printer's hours: %w", e)
	}
	return nil
}

// PrinterTimes reads the hours the printer prints in.
func (p *spoolPrinter) PrinterTimes() (uint32, uint32, error) {
	buf, err := sized(func(b *byte, size uint32, needed *uint32) (uintptr, error) {
		r, _, e := procGetPrinter.Call(uintptr(p.h), 2, uintptr(unsafe.Pointer(b)), uintptr(size), uintptr(unsafe.Pointer(needed)))
		return r, e
	})
	if err != nil {
		return 0, 0, err
	}
	pi := (*printerInfo2)(unsafe.Pointer(&buf[0]))
	return pi.StartTime, pi.UntilTime, nil
}

// deletePrinter deletes a printer with nothing but the right to delete it.
func deletePrinter(name string) error {
	p, err := openSpoolPrinter(name, accessDelete)
	if err != nil {
		if errors.Is(err, windows.ERROR_ACCESS_DENIED) {
			return ErrNeedsAdmin
		}
		return err
	}
	defer p.Close()
	if r, _, e := procDeletePrinter.Call(uintptr(p.h)); r == 0 {
		if errors.Is(e, windows.ERROR_ACCESS_DENIED) {
			return ErrNeedsAdmin
		}
		return fmt.Errorf("faxprinter: delete %q: %w", name, e)
	}
	return nil
}
